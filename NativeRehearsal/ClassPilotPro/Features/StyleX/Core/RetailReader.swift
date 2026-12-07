import Foundation

struct RetailOffer:Codable,Equatable {
    let title:String, variant:String, available:Bool, price:Int, original:Int?
}
enum RetailReader {
    static let hosts=["www.alkaramstudio.com","www.gulahmedshop.com","diners.com.pk","www.diners.com.pk"]
    static func endpoints(_ raw:String)throws ->(URL,URL){
        guard FashionRadar.link(raw),let u=URLComponents(string:raw),let host=u.host?.lowercased(),hosts.contains(host) else{throw StyleProfileIssue("Automatic lookup supports Alkaram Studio, Gul Ahmed Ideas and Diners product pages. Other shops can be recorded manually.")}
        let parts=u.path.split(separator:"/");guard let i=parts.firstIndex(of:"products"),i+2==parts.count,
            let handle=parts.last,!handle.isEmpty,handle.count<=180,handle.allSatisfy({$0.isASCII && ($0.isLetter || $0.isNumber || $0=="-" || $0=="_")}) else {throw StyleProfileIssue("Choose a product page with a /products/ address.")}
        let origin=URL(string:"https://"+host)!
        return (origin.appendingPathComponent("products/"+handle+".js"),origin.appendingPathComponent("cart.js"))
    }
    static func offers(product:Data,currency:Data)throws->[RetailOffer]{
        struct Product:Decodable {struct Variant:Decodable{let title:String,price:Int,compare_at_price:Int?,available:Bool};let title:String,variants:[Variant]}
        struct Currency:Decodable{let currency:String}
        guard let c=try? JSONDecoder().decode(Currency.self,from:currency),c.currency=="PKR" else{throw StyleProfileIssue("The store did not verify a PKR price. Keep the existing observation.")}
        guard let p=try? JSONDecoder().decode(Product.self,from:product),WardrobeRules.text(p.title,150),(1...250).contains(p.variants.count),p.variants.allSatisfy({WardrobeRules.text($0.title,150)&&LifestyleBook.money($0.price)&&LifestyleBook.money($0.compare_at_price)}) else{throw StyleProfileIssue("The retailer did not return verified product variants. Enter a manual observation if available.")}
        return p.variants.map{RetailOffer(title:p.title,variant:$0.title,available:$0.available,price:$0.price,original:($0.compare_at_price ?? 0)>$0.price ? $0.compare_at_price:nil)}
    }
}

