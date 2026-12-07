import Foundation

// No default production path. This build must never install or migrate live data.
enum StagePaths {
    static func root() throws -> URL {
        guard let path = ProcessInfo.processInfo.environment["LIFEX_STAGE_DIR"], !path.isEmpty else { throw InputError("Set LIFEX_STAGE_DIR to a verified rehearsal working folder. Original data was not opened.") }
        let url = URL(fileURLWithPath:path,isDirectory:true).standardizedFileURL.resolvingSymlinksInPath()
        let home = FileManager.default.homeDirectoryForCurrentUser
        let protected = ["Library/Application Support/ClassPilot Pro", "Library/Application Support/BabarSuite"].map { home.appendingPathComponent($0).resolvingSymlinksInPath().path }
        guard !protected.contains(where: { url.path == $0 || url.path.hasPrefix($0+"/") }), url.lastPathComponent == "working", FileManager.default.fileExists(atPath:url.appendingPathComponent("STAGING_ONLY").path), FileManager.default.fileExists(atPath:url.deletingLastPathComponent().appendingPathComponent("manifest.json").path) else { throw InputError("Not a verified rehearsal working folder.") }
        let manifest = try Data(contentsOf:url.deletingLastPathComponent().appendingPathComponent("manifest.json"))
        guard let value = try JSONSerialization.jsonObject(with:manifest) as? [String:Any], value["format"] as? String == "LifeX-staging-v1", value["productionApproved"] as? Bool == false else { throw InputError("Invalid staging manifest.") }
        return url
    }
    static func store(_ filename: String) throws -> URL {
        let root = try root(); let url = root.appendingPathComponent(filename)
        guard FileManager.default.fileExists(atPath:url.path), url.resolvingSymlinksInPath().path == url.path else { throw InputError("Missing or linked rehearsal database: \(filename)") }
        let attributes = try FileManager.default.attributesOfItem(atPath:url.path)
        guard (attributes[.referenceCount] as? NSNumber)?.intValue == 1 else { throw InputError("Rehearsal database must be an independent file.") }
        return url
    }
}
