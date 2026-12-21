//
//  InjectorV3+MachO.swift
//  TrollFools
//
//  Created by 82Flex on 2025/1/10.
//

import CryptoKit
import Foundation
import MachOKit
import OrderedCollections

extension InjectorV3 {
    func hasLiveLink(to target: URL) throws -> Bool {
        // Walk every Mach-O the bundle actually loads instead of resolving
        // paths from the launcher: Unity apps dlopen UnityFramework, so its
        // load commands are not reachable from the main executable's list.
        let wanted = target.lastPathComponent.lowercased()
        for candidate in try injectionCandidates() {
            let names = (try? loadedDylibsOfMachO(candidate)) ?? []
            if names.contains(where: { $0.lowercased().hasSuffix("/" + wanted) }) {
                return true
            }
        }
        return false
    }

    private func injectionCandidates() throws -> [URL] {
        var urls: [URL] = [executableURL]
        let enumerator = FileManager.default.enumerator(
            at: frameworksDirectoryURL,
            includingPropertiesForKeys: [.isRegularFileKey],
            options: [.skipsHiddenFiles]
        )
        while let url = enumerator?.nextObject() as? URL {
            if url.pathExtension == "dylib" || url.lastPathComponent == "UnityFramework" {
                urls.append(url)
            }
        }
        return urls
    }

    func isMachO(_ target: URL) -> Bool {
        if (try? MachOKit.loadFromFile(url: target)) != nil {
            true
        } else {
            false
        }
    }

    func isProtectedMachO(_ target: URL) throws -> Bool {
        let machOFile = try MachOKit.loadFromFile(url: target)
        switch machOFile {
        case let .machO(machOFile):
            for command in machOFile.loadCommands {
                switch command {
                case let .encryptionInfo(encryptionInfoCommand):
                    if encryptionInfoCommand.cryptid != 0 {
                        return true
                    }
                case let .encryptionInfo64(encryptionInfoCommand):
                    if encryptionInfoCommand.cryptid != 0 {
                        return true
                    }
                default:
                    continue
                }
            }
        case let .fat(fatFile):
            let machOFiles = try fatFile.machOFiles()
            for machOFile in machOFiles {
                for command in machOFile.loadCommands {
                    switch command {
                    case let .encryptionInfo(encryptionInfoCommand):
                        if encryptionInfoCommand.cryptid != 0 {
                            return true
                        }
                    case let .encryptionInfo64(encryptionInfoCommand):
                        if encryptionInfoCommand.cryptid != 0 {
                            return true
                        }
                    default:
                        continue
                    }
                }
            }
        }
        return false
    }

    func linkedDylibsRecursivelyOfMachO(_ target: URL, collected: OrderedSet<URL> = []) throws -> OrderedSet<URL> {
        if collected.contains(target) {
            return collected
        }

        var newCollected = collected
        newCollected.append(target)

        // If the Mach-O has a backup (made before injection), read load commands
        // from the original to avoid picking up previously-injected dylibs.
        let readTarget = hasAlternate(target) ? Self.alternateURL(for: target) : target
        let loadedDylibs = try loadedDylibsOfMachO(readTarget).compactMap({ resolveLoadCommand($0) })
        for dylib in loadedDylibs {
            newCollected = try linkedDylibsRecursivelyOfMachO(dylib, collected: newCollected)
        }

        return newCollected
    }

    func loadedDylibsOfMachO(_ target: URL) throws -> OrderedSet<String> {
        var dylibs = OrderedSet<String>()
        let machOFile = try MachOKit.loadFromFile(url: target)
        switch machOFile {
        case let .machO(machOFile):
            for command in machOFile.loadCommands {
                switch command {
                case let .loadDylib(loadDylibCommand):
                    dylibs.append(loadDylibCommand.dylib(in: machOFile).name)
                case let .loadWeakDylib(loadWeakDylibCommand):
                    dylibs.append(loadWeakDylibCommand.dylib(in: machOFile).name)
                default:
                    continue
                }
            }
        case let .fat(fatFile):
            let machOFiles = try fatFile.machOFiles()
            for machOFile in machOFiles {
                for command in machOFile.loadCommands {
                    switch command {
                    case let .loadDylib(loadDylibCommand):
                        dylibs.append(loadDylibCommand.dylib(in: machOFile).name)
                    case let .loadWeakDylib(loadWeakDylibCommand):
                        dylibs.append(loadWeakDylibCommand.dylib(in: machOFile).name)
                    default:
                        continue
                    }
                }
            }
        }
        return dylibs
    }

    func runtimePathsOfMachO(_ target: URL) throws -> OrderedSet<String> {
        var paths = OrderedSet<String>()
        let machOFile = try MachOKit.loadFromFile(url: target)
        switch machOFile {
        case let .machO(machOFile):
            for command in machOFile.loadCommands {
                switch command {
                case let .rpath(rpathCommand):
                    paths.append(rpathCommand.path(in: machOFile))
                default:
                    continue
                }
            }
        case let .fat(fatFile):
            let machOFiles = try fatFile.machOFiles()
            for machOFile in machOFiles {
                for command in machOFile.loadCommands {
                    switch command {
                    case let .rpath(rpathCommand):
                        paths.append(rpathCommand.path(in: machOFile))
                    default:
                        continue
                    }
                }
            }
        }
        return paths
    }

    func teamIdentifierOfMachO(_ target: URL) throws -> String? {
        let machOFile = try MachOKit.loadFromFile(url: target)
        switch machOFile {
        case let .machO(machOFile):
            if let codeSign = machOFile.codeSign, let teamID = codeSign.codeDirectory?.teamId(in: codeSign) {
                return teamID
            }
        case let .fat(fatFile):
            let machOFiles = try fatFile.machOFiles()
            for machOFile in machOFiles {
                if let codeSign = machOFile.codeSign, let teamID = codeSign.codeDirectory?.teamId(in: codeSign) {
                    return teamID
                }
            }
        }
        return nil
    }

    fileprivate func resolveLoadCommand(_ name: String) -> URL? {
        guard (name.hasPrefix("@rpath/") && !name.hasPrefix("@rpath/libswift")) || name.hasPrefix("@executable_path/") else {
            return nil
        }

        var resolvedName = name
        resolvedName = resolvedName
            .replacingOccurrences(of: "@executable_path/", with: executableURL.deletingLastPathComponent().path + "/")
        resolvedName = resolvedName
            .replacingOccurrences(of: "@rpath/", with: frameworksDirectoryURL.path + "/")

        let resolvedURL = URL(fileURLWithPath: resolvedName)
        guard FileManager.default.fileExists(atPath: resolvedURL.path) else {
            return nil
        }

        return resolvedURL
    }
}

// MARK: - Signature coverage

/// Verifies that the CodeDirectory of a Mach-O actually describes the bytes on
/// disk. A modified binary that kept an older signature still launches (the
/// trust cache accepts the cdhash) and then dies with SIGBUS the first time the
/// kernel faults in a `__TEXT` page whose hash does not match.
extension InjectorV3 {
    enum SignatureCheckError: LocalizedError {
        case notMachO, noSignature, malformed, mismatch

        var errorDescription: String? {
            switch self {
            case .notMachO: return "The injected game is not a Mach-O file."
            case .noSignature: return "The injected game carries no code signature."
            case .malformed: return "The code signature of the injected game is malformed."
            case .mismatch: return "The code signature does not cover the injected game binary."
            }
        }
    }

    /// Checks the launcher and every framework Mach-O the bundle ships.
    func verifyInjectionSignatures() throws {
        for candidate in try injectionCandidates() where isMachO(candidate) {
            try verifySignatureCoversFile(candidate)
        }
    }

    func verifySignatureCoversFile(_ target: URL) throws {
        let data = try Data(contentsOf: target, options: .mappedIfSafe)
        guard data.count > 32 else { throw SignatureCheckError.notMachO }

        let slice = try arm64SliceOffset(in: data)
        let signature = try codeSignatureRange(in: data, sliceOffset: slice)
        let directory = try codeDirectory(in: data, signatureOffset: signature.offset)

        let pageSize = 1 << Int(directory.pageSizeLog2)
        let pageCount = Int(directory.codeSlots)
        guard pageCount > 0, pageSize > 0, directory.hashSize > 0 else {
            throw SignatureCheckError.malformed
        }

        var samples: Set<Int> = [0, pageCount - 1]
        let stride = max(1, pageCount / 32)
        var index = 0
        while index < pageCount {
            samples.insert(index)
            index += stride
        }

        let codeLimit = Int(directory.codeLimit)
        for page in samples.sorted() {
            let start = page * pageSize
            let end = min(start + pageSize, codeLimit)
            guard start < end, slice + end <= data.count else { throw SignatureCheckError.malformed }

            let pageData = data.subdata(in: (slice + start)..<(slice + end))
            let digest: [UInt8]
            switch directory.hashType {
            case 1: digest = Array(Insecure.SHA1.hash(data: pageData))
            case 2: digest = Array(SHA256.hash(data: pageData))
            default: throw SignatureCheckError.malformed
            }

            let slotStart = directory.blobOffset + Int(directory.hashOffset) + page * directory.hashSize
            let slotEnd = slotStart + directory.hashSize
            guard slotEnd <= data.count else { throw SignatureCheckError.malformed }
            guard [UInt8](data[slotStart..<slotEnd]) == Array(digest.prefix(directory.hashSize)) else {
                throw SignatureCheckError.mismatch
            }
        }
    }

    private func arm64SliceOffset(in data: Data) throws -> Int {
        if data.beUInt32(at: 0) == 0xCAFEBABE {
            let count = Int(data.beUInt32(at: 4))
            guard count > 0, count < 32, 8 + count * 20 <= data.count else {
                throw SignatureCheckError.malformed
            }
            for index in 0..<count {
                let base = 8 + index * 20
                let cpuType = data.beUInt32(at: base)
                let offset = Int(data.beUInt32(at: base + 8))
                if cpuType == 0x0100000C, offset + 32 <= data.count {
                    return offset
                }
            }
            throw SignatureCheckError.malformed
        }
        guard data.leUInt32(at: 0) == 0xFEEDFACF else { throw SignatureCheckError.notMachO }
        return 0
    }

    private func codeSignatureRange(in data: Data, sliceOffset: Int) throws -> (offset: Int, size: Int) {
        guard data.leUInt32(at: sliceOffset) == 0xFEEDFACF else { throw SignatureCheckError.notMachO }
        let commandCount = Int(data.leUInt32(at: sliceOffset + 16))
        let commandSize = Int(data.leUInt32(at: sliceOffset + 20))
        guard commandCount > 0, commandCount < 4096, sliceOffset + 32 + commandSize <= data.count else {
            throw SignatureCheckError.malformed
        }
        var cursor = sliceOffset + 32
        let limit = cursor + commandSize
        for _ in 0..<commandCount {
            guard cursor + 8 <= limit else { throw SignatureCheckError.malformed }
            let command = data.leUInt32(at: cursor)
            let size = Int(data.leUInt32(at: cursor + 4))
            guard size >= 8, cursor + size <= limit else { throw SignatureCheckError.malformed }
            if command == 0x1D {
                guard size >= 16 else { throw SignatureCheckError.malformed }
                let offset = sliceOffset + Int(data.leUInt32(at: cursor + 8))
                let length = Int(data.leUInt32(at: cursor + 12))
                guard offset > 0, length > 0, offset + length <= data.count else {
                    throw SignatureCheckError.malformed
                }
                return (offset, length)
            }
            cursor += size
        }
        throw SignatureCheckError.noSignature
    }

    private struct CodeDirectoryInfo {
        let blobOffset: Int
        let hashOffset: UInt32
        let codeSlots: UInt32
        let codeLimit: UInt32
        let hashSize: Int
        let hashType: Int
        let pageSizeLog2: UInt8
    }

    private func codeDirectory(in data: Data, signatureOffset: Int) throws -> CodeDirectoryInfo {
        guard data.beUInt32(at: signatureOffset) == 0xFADE0CC0 else { throw SignatureCheckError.malformed }
        let count = Int(data.beUInt32(at: signatureOffset + 8))
        guard count > 0, count < 32, signatureOffset + 12 + count * 8 <= data.count else {
            throw SignatureCheckError.malformed
        }
        for index in 0..<count {
            let base = signatureOffset + 12 + index * 8
            guard data.beUInt32(at: base) == 0 else { continue }
            let blobOffset = signatureOffset + Int(data.beUInt32(at: base + 4))
            guard blobOffset + 44 <= data.count, data.beUInt32(at: blobOffset) == 0xFADE0C02 else {
                throw SignatureCheckError.malformed
            }
            return CodeDirectoryInfo(
                blobOffset: blobOffset,
                hashOffset: data.beUInt32(at: blobOffset + 16),
                codeSlots: data.beUInt32(at: blobOffset + 28),
                codeLimit: data.beUInt32(at: blobOffset + 32),
                hashSize: Int(data[blobOffset + 36]),
                hashType: Int(data[blobOffset + 37]),
                pageSizeLog2: data[blobOffset + 39]
            )
        }
        throw SignatureCheckError.noSignature
    }
}

private extension Data {
    func beUInt32(at offset: Int) -> UInt32 {
        guard offset >= 0, offset + 4 <= count else { return 0 }
        return withUnsafeBytes { raw -> UInt32 in
            let pointer = raw.bindMemory(to: UInt8.self)
            return UInt32(pointer[offset]) << 24 | UInt32(pointer[offset + 1]) << 16
                | UInt32(pointer[offset + 2]) << 8 | UInt32(pointer[offset + 3])
        }
    }

    func leUInt32(at offset: Int) -> UInt32 {
        guard offset >= 0, offset + 4 <= count else { return 0 }
        return withUnsafeBytes { raw -> UInt32 in
            let pointer = raw.bindMemory(to: UInt8.self)
            return UInt32(pointer[offset]) | UInt32(pointer[offset + 1]) << 8
                | UInt32(pointer[offset + 2]) << 16 | UInt32(pointer[offset + 3]) << 24
        }
    }
}
