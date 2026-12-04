import CoreData
import XCTest
@testable import PacBag

@MainActor
final class DeletedItemTests: XCTestCase {
    private var coreData: CoreDataManager!
    private var make: ModelFactory!

    override func setUp() async throws {
        coreData = CoreDataManager(inMemory: true)
        make = ModelFactory(context: coreData.context)
    }

    func testUndoBringsBackEveryValueAndTheBagWeight() throws {
        let context = coreData.context
        let bag = make.bag()
        let clothing = make.category("Clothing")
        let socks = make.subcategory("Socks", in: clothing)
        let item = make.item("Wool socks", in: bag, weight: 0.05, quantity: 3, isPacked: true,
                             category: "Clothing", subcategory: "Socks", description: "Grey pair")
        item.photoData = Data([1, 2, 3])
        item.weightSource = WeightSource.catalog.rawValue
        item.categoryEntity = clothing
        item.subcategoryEntity = socks
        bag.currentWeight = 2 + item.totalWeight
        try context.save()

        let snapshot = try XCTUnwrap(DeletedItem(item))
        QuickAdd.remove(item, in: context)
        XCTAssertEqual(bag.currentWeight, 2, accuracy: 0.0001)

        let back = try XCTUnwrap(snapshot.restore(in: context))
        XCTAssertEqual(back.id, snapshot.id)
        XCTAssertEqual(back.name, "Wool socks")
        XCTAssertEqual(back.weight, 0.05)
        XCTAssertEqual(back.quantity, 3)
        XCTAssertTrue(back.isPacked)
        XCTAssertEqual(back.category, "Clothing")
        XCTAssertEqual(back.subcategory, "Socks")
        XCTAssertEqual(back.itemDescription, "Grey pair")
        XCTAssertEqual(back.photoData, Data([1, 2, 3]))
        XCTAssertEqual(back.weightSource, WeightSource.catalog.rawValue)
        XCTAssertEqual(back.categoryEntity, clothing)
        XCTAssertEqual(back.subcategoryEntity, socks)
        XCTAssertEqual(back.bag, bag)
        XCTAssertEqual(bag.itemsArray, [back])
        XCTAssertEqual(bag.currentWeight, 2.15, accuracy: 0.0001)
    }

    func testUndoDoesNothingOnceTheBagIsGone() throws {
        let context = coreData.context
        let bag = make.bag()
        let item = make.item("Hat", in: bag, weight: 0.1)
        try context.save()

        let snapshot = try XCTUnwrap(DeletedItem(item))
        QuickAdd.remove(item, in: context)
        context.delete(bag)
        try context.save()

        XCTAssertNil(snapshot.restore(in: context))
        XCTAssertEqual(try context.count(for: Item.fetchRequest()), 0)
    }
}
