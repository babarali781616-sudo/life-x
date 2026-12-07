import Foundation
import XCTest
@testable import StyleXCore

final class PhaseEightTests: XCTestCase {
    private let jpeg = Data([255, 216, 255, 217])
    private func planned() -> ShoppingItem {
        ShoppingItem(id: UUID(), name: "Cotton shirt", category: "Clothing", subtype: "Casual shirt",
                     role: "Top", hex: "#656E5F", fabric: "Cotton poplin", fit: "Regular", season: "Summer",
                     occasion: "University", priority: "Useful", status: "Planned", notes: "", due: "",
                     url: "", target: 240000)
    }

    func testAtomicPurchaseAndPhotoSurviveRestartCorrectionAndRestore() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let url = root.appendingPathComponent("test.sqlite"), backup = root.appendingPathComponent("backup.sqlite")
        let store = try LooksStore(url: url)
        var i = planned()
        let pic = UUID()
        i.photo = pic
        let old = try store.change(store.load().revision) { $0.hairline = "Existing observation" }
        let staged = try store.change(old.revision, image: (pic, jpeg)) { d in
            var b = LifestyleBook.initial(d)
            b.items = [i]
            try LifestyleBook.save(b, to: &d)
        }
        var p = PurchaseInput(id: i.id, item: i.id, name: i.name, category: i.category, season: i.season,
                              day: "2027-04-15", total: 235550, notes: "")
        XCTAssertThrowsError(try store.shoppingPurchase(p, expected: staged.revision, thumbnail: Data([1])))
        XCTAssertEqual(try store.load().data, staged.data)
        let paid = try store.shoppingPurchase(p, expected: staged.revision, thumbnail: jpeg)
        XCTAssertThrowsError(try store.shoppingPurchase(p, expected: staged.revision, thumbnail: jpeg))
        XCTAssertEqual(try store.shoppingPurchase(p, expected: paid.revision, thumbnail: nil).revision, paid.revision)
        let g = try XCTUnwrap(paid.data.colourNotebook?.wardrobe.first)
        let imageID = try XCTUnwrap(g.details?.images.first)
        XCTAssertEqual(try store.wardrobeImage(imageID, size: .preview).data, jpeg)
        XCTAssertEqual(paid.data.lifestylePlanner?.expenses.count, 1)
        XCTAssertEqual(paid.data.colourNotebook?.wardrobe.count, 1)
        XCTAssertEqual(g.id, i.id)
        p.total = 222275
        let corrected = try store.change(paid.revision) { try LifestyleBook.record(p, correction: true, data: &$0) }
        XCTAssertEqual(corrected.data.colourNotebook?.wardrobe.first?.details?.price, 2222.75)
        XCTAssertEqual(corrected.data.lifestylePlanner?.expenses.first?.total, 222275)
        XCTAssertEqual(try LooksStore(url: url).load().data, corrected.data)
        try store.export(to: backup)
        let cleared = try store.change(corrected.revision) { $0.lifestylePlanner = nil }
        let restored = try store.restore(from: backup, expected: cleared.revision)
        XCTAssertEqual(restored.data, corrected.data)
        XCTAssertEqual(restored.data.hairline, "Existing observation")
        XCTAssertEqual(try store.photo(pic), jpeg)
        XCTAssertEqual(try store.wardrobeImage(imageID, size: .thumbnail).data, jpeg)
    }

    func testOnlyDatedPaidGarmentsMigrate() throws {
        let i = planned()
        var d = LooksData(), n = ColourNotebook.initial(), details = WardrobeItemDetails()
        n.wardrobe = [GarmentColourRecord(details: details, id: UUID(), role: i.role, name: i.name, hex: i.hex)]
        details.price = 0
        n.wardrobe.append(GarmentColourRecord(details: details, id: UUID(), role: i.role, name: "Undated", hex: i.hex))
        details.purchased = "2026-06-01"
        n.wardrobe.append(GarmentColourRecord(details: details, id: UUID(), role: i.role, name: "Free", hex: i.hex))
        d.colourNotebook = n
        let legacy = try JSONDecoder().decode(LooksData.self, from: JSONEncoder().encode(d))
        XCTAssertNil(legacy.lifestylePlanner)
        let b = LifestyleBook.initial(legacy)
        XCTAssertEqual(b.expenses.map(\.name), ["Free"])
        XCTAssertEqual(b.expenses.map(\.total), [0])
        try b.validate()
    }

    func testPurchasesRecordedDirectlyInWardrobeReconcileOnceAndKeepHistory() throws {
        var old = LooksData(), current = LooksData(), d = WardrobeItemDetails()
        d.purchased = "2027-02-10"; d.price = 100.25
        old.lifestylePlanner = LifestyleBook()
        current = old
        var n = ColourNotebook.initial()
        let g = GarmentColourRecord(details: d, id: UUID(), role: "Shoes", name: "Oxford", hex: "#232323")
        n.wardrobe = [g]; current.colourNotebook = n
        LifestyleBook.reconcileWardrobe(old, &current)
        XCTAssertEqual(current.lifestylePlanner?.expenses.map(\.total), [10025])
        old = current; current.colourNotebook?.wardrobe[0].details?.price = 91.5
        LifestyleBook.reconcileWardrobe(old, &current)
        XCTAssertEqual(current.lifestylePlanner?.expenses.map(\.total), [9150])
        old = current; current.colourNotebook?.wardrobe = []
        LifestyleBook.reconcileWardrobe(old, &current)
        XCTAssertEqual(current.lifestylePlanner?.expenses.first?.garment, g.id)
    }
    func testGroomingEditsKeepOneExpenseAndRejectOrphanedSupply() throws {
        var d = LooksData()
        var product = GroomingProduct(id: UUID(), name: "Cleanser", kind: "Face cleanser", purchased: "2026-06-01",
                                      expiry: "", replace: "", quantity: "Full", sensitivities: "", notes: "",
                                      price: 90000, supply: nil, archived: false)
        try LifestyleBook.storeProduct(product, data: &d)
        product.quantity = "Half"; product.price = 89950
        try LifestyleBook.storeProduct(product, data: &d)
        XCTAssertEqual(d.lifestylePlanner?.expenses.map(\.total), [89950])
        product.supply = UUID()
        XCTAssertThrowsError(try LifestyleBook.storeProduct(product, data: &d))
        var bad = try XCTUnwrap(d.lifestylePlanner)
        bad.expenses = []
        XCTAssertThrowsError(try LifestyleBook.save(bad, to: &d))
    }

    func testCalendarBudgetReferencesAndListingHistoryValidation() throws {
        var b = LifestyleBook(), i = planned(), d = LooksData()
        i.list = UUID()
        b.items = [i]
        XCTAssertThrowsError(try b.validate())
        i.list = nil; b.items = [i]
        let q = PriceObservation(id: UUID(), day: "2027-04-01", price: 20000, sale: nil, shipping: nil, stock: "Unknown", sizes: "")
        b.listings = [ProductListing(id: UUID(), item: i.id, retailer: "Local", title: i.name, url: "", policy: "", specs: "", comparable: false, history: [q])]
        try LifestyleBook.save(b, to: &d)
        b.listings[0].history[0].price = 1
        XCTAssertThrowsError(try LifestyleBook.save(b, to: &d))
        b = try XCTUnwrap(d.lifestylePlanner)
        b.budgets = [FashionBudget(month: "2027-04", limits: ["Monthly": -1], rollover: true)]
        XCTAssertThrowsError(try b.validate())
        b.budgets = []
        var event = OutfitEntry(id: UUID(), day: "2027-04-01", time: "09:00", activity: "Exam", title: "Studio",
                               notes: "", grooming: "", weather: "", source: nil, saved: nil, rotation: nil, pieces: [])
        b.entries = [event]; try LifestyleBook.save(b, to: &d)
        event.id = UUID(); b.entries.append(event)
        XCTAssertThrowsError(try b.validate())
        b.entries[1].activity = "Meeting"
        try b.validate()
        b.entries[1].day = "2027-02-30"
        XCTAssertThrowsError(try b.validate())
    }

    func testRetailAdapterRequiresPublicProductAndExplicitPKR() throws {
        let paths = try RetailReader.endpoints("https://diners.com.pk/products/shirt?variant=12")
        XCTAssertEqual(paths.0.absoluteString, "https://diners.com.pk/products/shirt.js")
        XCTAssertEqual(paths.1.path, "/cart.js")
        for input in ["https://example.com/products/abc", "https://diners.com.pk/account", "http://diners.com.pk/products/foo"] {
            XCTAssertThrowsError(try RetailReader.endpoints(input))
        }
        let bytes = Data(#"{"title":"Test","variants":[{"title":"M","available":false,"price":20000,"compare_at_price":25000}]}"#.utf8)
        let offers = try RetailReader.offers(product: bytes, currency: Data(#"{"currency":"PKR"}"#.utf8))
        XCTAssertEqual(offers.map(\.price), [20000]); XCTAssertEqual(offers[0].original, 25000)
        XCTAssertFalse(offers[0].available)
        XCTAssertThrowsError(try RetailReader.offers(product: bytes, currency: Data(#"{"currency":"USD"}"#.utf8)))
        XCTAssertThrowsError(try RetailReader.offers(product: Data(), currency: Data(#"{"currency":"PKR"}"#.utf8)))
    }
}
