//
//  Scrambler.swift
//  Cubist
//

import Foundation

struct Scrambler {
    private static let faces = ["U", "D", "F", "B", "L", "R"]
    private static let modifiers = ["", "'", "2"]
    private static let oppositeFace: [String: String] = [
        "U": "D", "D": "U",
        "F": "B", "B": "F",
        "L": "R", "R": "L",
    ]

    /// Produces a WCA-style 3×3 scramble as a space-joined move string.
    static func generate(length: Int = 20, seed: UInt64? = nil) -> String {
        if let seed {
            var generator = SeededGenerator(seed: seed)
            return generate(length: length, generator: &generator)
        }
        var generator = SystemRandomNumberGenerator()
        return generate(length: length, generator: &generator)
    }

    private static func generate<R: RandomNumberGenerator>(
        length: Int,
        generator: inout R
    ) -> String {
        var chosenFaces: [String] = []
        chosenFaces.reserveCapacity(length)
        var moves: [String] = []
        moves.reserveCapacity(length)

        for _ in 0..<length {
            let validFaces = faces.filter { face in
                isValidFace(face, after: chosenFaces)
            }
            let face = validFaces.randomElement(using: &generator)!
            let modifier = modifiers.randomElement(using: &generator)!
            chosenFaces.append(face)
            moves.append(face + modifier)
        }

        return moves.joined(separator: " ")
    }

    private static func isValidFace(_ face: String, after history: [String]) -> Bool {
        guard let last = history.last else { return true }
        if face == last { return false }

        guard history.count >= 2 else { return true }
        let twoBack = history[history.count - 2]
        let oneBack = history[history.count - 1]
        if face == twoBack, oppositeFace[face] == oneBack {
            return false
        }
        return true
    }
}

// MARK: - Seeded RNG

struct SeededGenerator: RandomNumberGenerator {
    private var state: UInt64

    init(seed: UInt64) {
        state = seed == 0 ? 0xDEAD_BEEF : seed
    }

    mutating func next() -> UInt64 {
        // SplitMix64
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}
