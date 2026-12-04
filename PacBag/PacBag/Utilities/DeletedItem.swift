import CoreData

/// A deleted item's values, so Undo can make it again. The delete itself is saved and synced
/// right away, because holding it back would leave a row that's gone on screen but not in the store.
@MainActor
struct DeletedItem {
    let id: UUID
    let name: String
    let weight: Double
    let isPacked: Bool
    let category: String?
    let subcategory: String?
    let itemDescription: String?
    let quantity: Int32
    let photoData: Data?
    let weightSource: String?
    let bag: Bag
    let categoryEntity: Category?
    let subcategoryEntity: SubCategory?

    init?(_ item: Item) {
        guard !item.isGone, let bag = item.bag else { return nil }
        id = item.id
        name = item.name
        weight = item.weight
        isPacked = item.isPacked
        category = item.category
        subcategory = item.subcategory
        itemDescription = item.itemDescription
        quantity = item.quantity
        photoData = item.photoData
        weightSource = item.weightSource
        self.bag = bag
        categoryEntity = item.categoryEntity
        subcategoryEntity = item.subcategoryEntity
    }

    /// Puts the item back in its bag. Nil when the bag was deleted in the meantime.
    @discardableResult
    func restore(in context: NSManagedObjectContext) -> Item? {
        guard !bag.isGone else { return nil }
        let item = Item(context: context)
        item.id = id
        item.name = name
        item.weight = weight
        item.isPacked = isPacked
        item.category = category
        item.subcategory = subcategory
        item.itemDescription = itemDescription
        item.quantity = quantity
        item.photoData = photoData
        item.weightSource = weightSource
        item.bag = bag
        item.categoryEntity = categoryEntity.flatMap { $0.isGone ? nil : $0 }
        item.subcategoryEntity = subcategoryEntity.flatMap { $0.isGone ? nil : $0 }
        bag.currentWeight += item.totalWeight
        try? context.save()
        return item
    }
}
