import Foundation

// Uses a synthetic shortlist and a test credential only. The Python harness supplies its loopback URL.
@main struct StylistProviderProbe {
    static func main() async {
        do {
            let args=CommandLine.arguments
            let adapter=try CompatibleStylistProvider(endpoint:args[1],model:args[2],stream:args[3]=="stream",timeout:args[2]=="timeout" ? 0.4:18)
            let id=UUID(uuidString:"CA000000-0000-4000-8000-000000000001")!
            let c=StylistCandidate(id:id,slots:["Trousers"],palette:["#FFFFFF"],factors:Dictionary(uniqueKeysWithValues:StylistBook.keys.map{($0,60)}),style:"Minimalist",occasion:"University")
            let v=try await adapter.rank([c],key:"fixture-only"){_ in}
            print(v.vote.choice.uuidString,v.vote.factor,v.input ?? -1,v.output ?? -1)
        }catch{
            FileHandle.standardError.write(Data(error.localizedDescription.utf8));exit(1)
        }
    }
}
