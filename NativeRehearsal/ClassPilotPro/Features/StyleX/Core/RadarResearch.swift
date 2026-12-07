import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
#if canImport(FoundationXML)
import FoundationXML
#endif

enum RadarPublisher: String, CaseIterable {
    case guardian = "Guardian menswear", dawn = "Dawn Images"
    var endpoint: URL {
        switch self {
        case .guardian: return URL(string:"https://www.theguardian.com/fashion/mens-fashion/rss")!
        case .dawn: return URL(string:"https://images.dawn.com/feeds/latest-news")!
        }
    }
}
/// Fixed publisher endpoints. No user ID, wardrobe data, cookies, API keys or query parameters.
final class RadarFeed: NSObject, XMLParserDelegate {
    private var publisher:RadarPublisher = .guardian
    private var validArticles=0
    static let limit = 1_500_000
    private var items:[RadarLead]=[], values:[String:String]=[:], tag="", item=false
    private let format:DateFormatter = {
        let f=DateFormatter(); f.locale=Locale(identifier:"en_US_POSIX");f.dateFormat="EEE, dd MMM yyyy HH:mm:ss Z";return f
    }()
    static func parse(_ data:Data,publisher:RadarPublisher = .guardian)throws -> [RadarLead] {
        guard data.count<=limit, let s=String(data:data,encoding:.utf8),!s.localizedCaseInsensitiveContains("<!DOCTYPE"),!s.localizedCaseInsensitiveContains("<!ENTITY") else {throw StyleProfileIssue("Unsupported or oversized RSS document.")}
        let reader=RadarFeed(),parser=XMLParser(data:data)
        reader.publisher=publisher;parser.delegate=reader;parser.shouldResolveExternalEntities=false
        guard parser.parse(),reader.validArticles>0 else{throw StyleProfileIssue("The feed had no valid, dated publisher articles.")}
        return reader.items
    }
    func parser(_ parser:XMLParser,didStartElement elementName:String,namespaceURI:String?,qualifiedName qName:String?,attributes attributeDict:[String:String]=[:]) {
        if elementName=="item" {values=[:];item=true}
        tag=item && ["title","link","pubDate","category"].contains(elementName) ? elementName:""
    }
    func parser(_ parser:XMLParser,foundCharacters string:String) {if !tag.isEmpty && (values[tag]?.utf8.count ?? 0)<4000 {values[tag,default:""]+=string}}
    func parser(_ parser:XMLParser,foundCDATA data:Data){self.parser(parser,foundCharacters:String(decoding:data,as:UTF8.self))}
    func parser(_ parser:XMLParser,didEndElement elementName:String,namespaceURI:String?,qualifiedName qName:String?) {
        tag=""
        if elementName=="item" {
            defer {item=false}
            let url=(values["link"] ?? "").trimmingCharacters(in:.whitespacesAndNewlines),title=(values["title"] ?? "").trimmingCharacters(in:.whitespacesAndNewlines)
            guard items.count<100,FashionRadar.text(title,300),FashionRadar.link(url),URL(string:url)?.host==publisher.endpoint.host,
                  let date=format.date(from:(values["pubDate"] ?? "").trimmingCharacters(in:.whitespacesAndNewlines)),date<=Date().addingTimeInterval(300) else{return}
            validArticles+=1
            if publisher == .dawn {
                let keywords=["fashion","menswear","runway","couture","kameez","kurta","waistcoat","shalwar","eid style","fashion week","streetwear","designer collection"]
                guard values["category"]?.lowercased()=="style" || keywords.contains(where:title.lowercased().contains) else{return}
            }
            items.append(RadarLead(title:title,url:url,published:FashionRadar.day(date)))
        }
    }
}
/// Keep one ephemeral connection pool for both publishers. Allocate it on the first request.
final class RadarTransfer: NSObject, URLSessionDataDelegate, @unchecked Sendable {
    static let shared=RadarTransfer()
    private final class Pending {
        let continuation:CheckedContinuation<Data,Error>
        var bytes=Data(), failure:Error?
        init(_ continuation:CheckedContinuation<Data,Error>){self.continuation=continuation}
    }
    private final class Cancellation: @unchecked Sendable {
        private let lock=NSLock()
        private var task:URLSessionDataTask?,cancelled=false
        func start(_ newTask:URLSessionDataTask){
            lock.lock();task=newTask;let stop=cancelled;lock.unlock()
            newTask.resume();if stop {newTask.cancel()}
        }
        func cancel(){lock.lock();cancelled=true;let t=task;lock.unlock();t?.cancel()}
    }
    private let lock=NSLock()
    private var pending:[Int:Pending]=[:]
    private var pool:URLSession!
    private override init(){
        super.init()
        let cfg=URLSessionConfiguration.ephemeral
        cfg.timeoutIntervalForRequest=12;cfg.timeoutIntervalForResource=25
        cfg.httpShouldSetCookies=false;cfg.httpCookieStorage=nil;cfg.urlCredentialStorage=nil;cfg.urlCache=nil
        cfg.httpMaximumConnectionsPerHost=1
        let queue=OperationQueue();queue.maxConcurrentOperationCount=1
        pool=URLSession(configuration:cfg,delegate:self,delegateQueue:queue)
    }
    func fetch(_ publisher:RadarPublisher = .guardian) async throws -> [RadarLead] {
        let bytes=try await read(publisher.endpoint,accept:"application/rss+xml, application/xml")
        return try RadarFeed.parse(bytes,publisher:publisher)
    }
    func retail(_ address:String)async throws ->[RetailOffer] {
        let (product,currency)=try RetailReader.endpoints(address)
        let quote=try await read(product,accept:"application/json")
        let currencyData=try await read(currency,accept:"application/json")
        return try RetailReader.offers(product:quote,currency:currencyData)
    }
    private func read(_ url:URL,accept:String)async throws->Data {
        let cancellation=Cancellation()
        let bytes:Data=try await withTaskCancellationHandler(operation:{
            try Task.checkCancellation()
            return try await withCheckedThrowingContinuation { continuation in
                var req=URLRequest(url:url)
                req.setValue(accept,forHTTPHeaderField:"Accept")
                let task=pool.dataTask(with:req)
                lock.lock();pending[task.taskIdentifier]=Pending(continuation);lock.unlock()
                cancellation.start(task)
            }
        },onCancel:{cancellation.cancel()})
        try Task.checkCancellation()
        return bytes
    }
    private func record(_ task:URLSessionTask)->Pending? {
        lock.lock();defer{lock.unlock()};return pending[task.taskIdentifier]
    }
    func urlSession(_ session:URLSession,task:URLSessionTask,willPerformHTTPRedirection response:HTTPURLResponse,newRequest request:URLRequest,completionHandler:@escaping(URLRequest?)->Void){completionHandler(nil)}
    func urlSession(_ session:URLSession,dataTask:URLSessionDataTask,didReceive response:URLResponse,completionHandler:@escaping(URLSession.ResponseDisposition)->Void){
        guard let h=response as? HTTPURLResponse,h.statusCode==200,response.expectedContentLength<=Int64(RadarFeed.limit) else {
            record(dataTask)?.failure=StyleProfileIssue("Publisher unavailable or response too large (HTTP "+String((response as? HTTPURLResponse)?.statusCode ?? 0)+"). Cached research is available.")
            completionHandler(.cancel);return
        }
        completionHandler(.allow)
    }
    func urlSession(_ session:URLSession,dataTask:URLSessionDataTask,didReceive bytes:Data){
        guard let r=record(dataTask) else{return}
        guard r.bytes.count+bytes.count<=RadarFeed.limit else{r.failure=StyleProfileIssue("The feed exceeded its size limit.");dataTask.cancel();return}
        r.bytes.append(bytes)
    }
    func urlSession(_ session:URLSession,task:URLSessionTask,didCompleteWithError error:Error?){
        lock.lock();let r=pending.removeValue(forKey:task.taskIdentifier);lock.unlock()
        guard let r=r else{return}
        if let issue=r.failure ?? error {r.continuation.resume(throwing:issue)}else{r.continuation.resume(returning:r.bytes)}
    }
}
