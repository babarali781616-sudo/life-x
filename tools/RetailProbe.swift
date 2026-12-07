import Foundation

/// Reads one public product, using the same bounded storefront reader as the app.
@main struct RetailProbe {
    static func main() async {
        guard CommandLine.arguments.count == 2 else { print("Supply a supported public product URL."); exit(2) }
        do {
            let offers = try await RadarTransfer.shared.retail(CommandLine.arguments[1])
            print("Verified PKR currency and \(offers.count) retailer variants for \(offers[0].title).")
        } catch {
            print("Lookup unavailable. \(error.localizedDescription)")
            exit(1)
        }
    }
}
