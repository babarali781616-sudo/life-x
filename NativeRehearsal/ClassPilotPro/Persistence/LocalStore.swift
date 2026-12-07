import Foundation
import CoreData
import Darwin

private final class StoreLock {
    private let descriptor: Int32
    init(_ file: URL) throws {
        let fd = Darwin.open(file.path + ".lock", O_CREAT | O_RDWR, mode_t(0o600))
        guard fd >= 0 else { throw InputError("Cannot open the database lock file. Check the folder permissions.") }
        guard flock(fd, LOCK_EX | LOCK_NB) == 0 else {
            Darwin.close(fd)
            throw InputError("The database is in use. Close the other ClassPilot instance, then retry.")
        }
        descriptor = fd
    }
    deinit { Darwin.close(descriptor) }
}


/// Each collection has its own rows. A course owns its ordered sessions and periods.
final class LocalStore {
    private let writerLock: StoreLock?
    let context: NSManagedObjectContext
    private let coordinator: NSPersistentStoreCoordinator
    static func folder() throws -> URL {
        try StagePaths.root()
    }
    init(url: URL?) throws {
        writerLock = try url.map(StoreLock.init)
        let model = NSManagedObjectModel()
        let entity = NSEntityDescription()
        entity.name = "LocalRecord"
        entity.managedObjectClassName = NSStringFromClass(NSManagedObject.self)
        func attribute(_ name: String, _ type: NSAttributeType) -> NSAttributeDescription {
            let a = NSAttributeDescription()
            a.name = name; a.attributeType = type; a.isOptional = false
            return a
        }
        entity.properties = [attribute("key", .stringAttributeType), attribute("kind", .stringAttributeType),
                             attribute("position", .integer64AttributeType), attribute("payload", .binaryDataAttributeType)]
        entity.uniquenessConstraints = [["key"]]
        model.entities = [entity]
        let persistentCoordinator = NSPersistentStoreCoordinator(managedObjectModel: model)
        try persistentCoordinator.addPersistentStore(ofType: url == nil ? NSInMemoryStoreType : NSSQLiteStoreType, configurationName: nil, at: url, options: nil)
        coordinator = persistentCoordinator
        context = NSManagedObjectContext(concurrencyType: .mainQueueConcurrencyType)
        context.persistentStoreCoordinator = coordinator
        context.undoManager = nil
        context.mergePolicy = NSErrorMergePolicy
    }
    func load() throws -> DataSet {
        let request = NSFetchRequest<NSManagedObject>(entityName: "LocalRecord")
        request.sortDescriptors = [NSSortDescriptor(key: "position", ascending: true)]
        let rows = try context.fetch(request)
        if rows.isEmpty {
            let initial = DataSet()
            try write(initial, previous: nil)
            return initial
        }
        var data = DataSet()
        data.profiles = []
        var settingsRead = false
        let d = JSONDecoder()
        for row in rows {
            guard let bytes = row.value(forKey: "payload") as? Data, let kind = row.value(forKey: "kind") as? String else { throw InputError("A stored record is incomplete.") }
            switch kind {
            case "course": data.courses.append(try d.decode(Course.self, from: bytes))
            case "meal": data.meals.append(try d.decode(Meal.self, from: bytes))
            case "profile": data.profiles.append(try d.decode(Profile.self, from: bytes))
            case "intake": data.intakes.append(try d.decode(Intake.self, from: bytes))
            case "skip": data.skips.append(try d.decode(Skip.self, from: bytes))
            case "settings":
                guard !settingsRead else { throw InputError("Duplicate preference record in database.") }
                data.settings = try d.decode(Preferences.self, from: bytes); settingsRead = true
            default: throw InputError("The database contains an unfamiliar record type.")
            }
        }
        guard settingsRead else { throw InputError("The database is missing its preferences record.") }
        try data.validate()
        return data
    }
    func write(_ next: DataSet, previous: DataSet?) throws {
        try next.validate()
        let encoder = JSONEncoder()
        func sync<T: Encodable & Equatable>(_ kind: String, _ old: [T], _ new: [T], id: (T) -> String) throws {
            guard old != new else { return }
            let prior = Dictionary(uniqueKeysWithValues: old.enumerated().map { (id($0.element), ($0.offset, $0.element)) })
            let newIDs = Set(new.map(id))
            let removed = Set(prior.keys).subtracting(newIDs)
            let changes = new.enumerated().filter { index, value in
                guard let pair = prior[id(value)] else { return true }
                return pair.0 != index || pair.1 != value
            }
            let keys = (Array(removed) + changes.map { id($0.element) }).map { kind + "/" + $0 }
            // Fetch the local collection once, avoiding SQLite's IN parameter limit during bulk imports.
            let query = NSFetchRequest<NSManagedObject>(entityName: "LocalRecord")
            query.predicate = NSPredicate(format: "kind == %@", kind)
            let wanted = Set(keys)
            var existing: [String: NSManagedObject] = [:]
            for row in try context.fetch(query) {
                if let key = row.value(forKey: "key") as? String, wanted.contains(key) { existing[key] = row }
            }
            for short in removed {
                if let row = existing[kind + "/" + short] { context.delete(row) }
            }
            for (index, value) in changes {
                let key = kind + "/" + id(value)
                let row = existing[key] ?? NSEntityDescription.insertNewObject(forEntityName: "LocalRecord", into: context)
                row.setValue(key, forKey: "key"); row.setValue(kind, forKey: "kind")
                row.setValue(Int64(index), forKey: "position")
                row.setValue(try encoder.encode(value), forKey: "payload")
            }
        }
        do {
            try sync("course", previous?.courses ?? [], next.courses) { $0.id }
            try sync("meal", previous?.meals ?? [], next.meals) { $0.id }
            try sync("intake", previous?.intakes ?? [], next.intakes) { $0.id }
            try sync("skip", previous?.skips ?? [], next.skips) { $0.id }
            try sync("profile", previous?.profiles ?? [], next.profiles) { $0.id.rawValue }
            try sync("settings", previous.map { [$0.settings] } ?? [], [next.settings]) { _ in "preferences" }
            if context.hasChanges { try context.save() }
        } catch { context.rollback(); throw error }
    }
    static func safetyCopy(_ data: DataSet) throws -> URL {
        let parent = try folder().appendingPathComponent("Safety Backups", isDirectory: true)
        try FileManager.default.createDirectory(at: parent, withIntermediateDirectories: true)
        let name = "\(Day.key())-\(UUID().uuidString).json"
        let file = parent.appendingPathComponent(name)
        try Backups.encode(data).write(to: file, options: .atomic)
        return file
    }
}
