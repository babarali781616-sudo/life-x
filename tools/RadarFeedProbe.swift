import Foundation

/// Exercise the same parser, transport and duplicate handling as the native workspace.
@main struct RadarFeedProbe {
    static func main() async throws {
        let args=CommandLine.arguments.dropFirst()
        for (index,publisher) in RadarPublisher.allCases.enumerated() {
            let leads:[RadarLead]
            if !args.isEmpty {
                guard index<args.count else{continue}
                leads=try RadarFeed.parse(Data(contentsOf:URL(fileURLWithPath:Array(args)[index])),publisher:publisher)
            } else {leads=try await RadarTransfer.shared.fetch(publisher)}
            var r=FashionRadar.initial()
            if leads.isEmpty {print(publisher.rawValue+" · valid publisher issue with zero matching headlines");continue}
            try r.merge(leads,publisher:publisher.rawValue);let first=r.inbox.count
            try r.merge(leads,publisher:publisher.rawValue)
            guard r.inbox.count==first,r.history.last?.newCount==0 else{throw StyleProfileIssue("Duplicate metadata after replay.")}
            print(publisher.rawValue+" · "+String(leads.count)+" dated entries, "+String(first)+" unique URLs, zero additions on replay.")
        }
    }
}
