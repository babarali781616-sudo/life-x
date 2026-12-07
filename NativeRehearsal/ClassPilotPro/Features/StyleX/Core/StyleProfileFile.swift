import Foundation
#if canImport(Darwin)
import Darwin
#else
import Glibc
#endif

struct StyleSnapshot: Equatable {
    let profile: StyleProfile
    let revision: UUID?
}

struct StyleProfileFile {
    let root: URL
    static let filename = "StyleXProfile.json"
    static let previousFilename = "StyleXProfile.previous.json"
    private var url: URL { root.appendingPathComponent(Self.filename) }

    private struct Header: Decodable {
        let format: String
        let version: Int
    }
    private struct Document: Codable {
        let format: String
        let version: Int
        let revision: UUID
        let profile: StyleProfile
    }

    static func readDocument(at file: URL) throws -> Data {
        let limit = 256 * 1024
        let handle = try FileHandle(forReadingFrom: file)
        defer { try? handle.close() }
        var data = Data()
        while data.count <= limit {
            let chunk = try handle.read(upToCount: limit + 1 - data.count)
            guard let chunk = chunk, !chunk.isEmpty else { return data }
            data.append(chunk)
        }
        throw StyleProfileIssue("This file exceeds the STYLE X profile size limit.")
    }

    static func decode(_ bytes: Data) throws -> StyleSnapshot {
        let decoder = JSONDecoder()
        let header = try decoder.decode(Header.self, from: bytes)
        guard header.format == "LIFE X Style Profile", header.version == 1 else {
            throw StyleProfileIssue("This file is not a supported STYLE X profile backup.")
        }
        let document = try decoder.decode(Document.self, from: bytes)
        try document.profile.validate()
        return StyleSnapshot(profile: document.profile, revision: document.revision)
    }

    static func encode(_ snapshot: StyleSnapshot) throws -> Data {
        try snapshot.profile.validate()
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try encoder.encode(Document(format: "LIFE X Style Profile", version: 1,
                                           revision: snapshot.revision ?? UUID(), profile: snapshot.profile))
    }

    private func read(_ file: URL) throws -> Data? {
        let attributes: [FileAttributeKey: Any]
        do { attributes = try FileManager.default.attributesOfItem(atPath: file.path) }
        catch let error as NSError where error.domain == NSCocoaErrorDomain &&
            [NSFileReadNoSuchFileError, NSFileNoSuchFileError].contains(error.code) { return nil }
        guard attributes[.type] as? FileAttributeType == .typeRegular,
              (attributes[.referenceCount] as? NSNumber)?.intValue == 1 else {
            throw StyleProfileIssue("The profile must be an independent regular file.")
        }
        return try Self.readDocument(at: file)
    }

    func load() throws -> StyleSnapshot {
        guard let bytes = try read(url) else { return StyleSnapshot(profile: StyleProfile(), revision: nil) }
        return try Self.decode(bytes)
    }

    func erase(revision: UUID?) throws {
        let lock = open(root.appendingPathComponent(".stylex.lock").path, O_RDWR | O_CREAT | O_NOFOLLOW, 0o600)
        guard lock >= 0 else { throw StyleProfileIssue("Could not open the profile lock.") }
        defer { _ = close(lock) }
        guard flock(lock, LOCK_EX | LOCK_NB) == 0, try load().revision == revision else {
            throw StyleProfileIssue("The profile changed or is being saved. Reload it before erasing.")
        }
        let previous = root.appendingPathComponent(Self.previousFilename)
        if try read(previous) != nil { try FileManager.default.removeItem(at: previous) }
        if try read(url) != nil { try FileManager.default.removeItem(at: url) }
    }

    func save(_ profile: StyleProfile, replacing revision: UUID?, restoring: Bool = false) throws -> StyleSnapshot {
        try profile.validate()
        let lock = open(root.appendingPathComponent(".stylex.lock").path, O_RDWR | O_CREAT | O_NOFOLLOW, 0o600)
        guard lock >= 0 else { throw StyleProfileIssue("Could not open the STYLE X write lock.") }
        defer { _ = close(lock) }
        guard flock(lock, LOCK_EX | LOCK_NB) == 0 else {
            throw StyleProfileIssue("Another save is in progress. Try saving again.")
        }
        let previous = try read(url)
        let current = try previous.map(Self.decode)
        guard current?.revision == revision else {
            throw StyleProfileIssue("The saved profile changed. Cancel this edit and reopen the current profile.")
        }
        if let current = current, current.profile == profile { return current }

        var nextProfile = profile
        let oldValues = current?.profile.measuredValues ?? [:]
        if !restoring && oldValues != profile.measuredValues {
            var history = current?.profile.measurementHistory ?? []
            if history.isEmpty && !oldValues.isEmpty {
                // The earlier measurement date is unknown. This records the time it was captured.
                history.append(MeasurementRecord(date: Date(), values: oldValues))
            }
            history.append(MeasurementRecord(date: Date(), values: profile.measuredValues))
            nextProfile.measurementHistory = history
        }
        let next = StyleSnapshot(profile: nextProfile, revision: UUID())
        let data = try Self.encode(next)
        guard data.count <= 256 * 1024 else { throw StyleProfileIssue("Export and trim the measurement history before saving.") }
        if let previous = previous {
            let backup = root.appendingPathComponent(Self.previousFilename)
            _ = try read(backup)
            try previous.write(to: backup, options: .atomic)
        }
        try data.write(to: url, options: .atomic)
        return next
    }
}
