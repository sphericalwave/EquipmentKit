//
//  EquipmentModel.swift
//  EquipmentKit
//
//  The contract between a set-logging UI and a piece of training equipment.
//  An equipment package (ClubbellKit, KettlebellKit, …) describes WHAT gets
//  recorded per set (`Payload`), HOW the athlete enters it (`InputView`), and
//  how a recorded payload reads back in history (`summary`).
//
//  Payloads persist as JSON `Data` in the host app's own store (SwiftData,
//  CoreData, files — EquipmentKit has no persistence opinion).
//

import SwiftUI

public protocol EquipmentModel {
    /// The per-set record for this equipment (weight, height, grip, …).
    associatedtype Payload: Codable & Equatable & Sendable
    associatedtype InputView: View

    /// Stable identifier, also stamped into encoded payloads ("clubbell", …).
    static var equipmentID: String { get }
    static var displayName: String { get }
    /// Section title for the input row(s) in a set-logging form.
    static var inputTitle: String { get }

    /// One-line reading of a recorded payload for history rows.
    static func summary(_ payload: Payload) -> String

    /// Input UI for the set-logging form. `payload` is nil until the athlete
    /// enters something; `suggested` prefills from the previous set.
    @MainActor
    static func inputView(payload: Binding<Payload?>, suggested: Payload?) -> InputView

    /// Whether the payload is complete enough to save the set.
    /// Defaults to true (equipment detail optional).
    static func isValid(_ payload: Payload?) -> Bool
}

public extension EquipmentModel {
    static func isValid(_ payload: Payload?) -> Bool { true }
}

// MARK: - Payload wire format

/// Envelope stored in the host's `equipmentData` column. Carries the
/// equipment ID so history rows can decode payloads from mixed-equipment
/// sessions (and future readers can skip unknown equipment).
struct PayloadEnvelope<P: Codable>: Codable {
    let equipment: String
    let payload: P
}

public enum EquipmentPayloadCodec {
    public static func encode<M: EquipmentModel>(_ model: M.Type, _ payload: M.Payload?) -> Data? {
        guard let payload else { return nil }
        return try? JSONEncoder().encode(PayloadEnvelope(equipment: M.equipmentID, payload: payload))
    }

    /// Returns nil when `data` is absent, malformed, or recorded by a
    /// different equipment model.
    public static func decode<M: EquipmentModel>(_ model: M.Type, from data: Data?) -> M.Payload? {
        guard let data,
              let envelope = try? JSONDecoder().decode(PayloadEnvelope<M.Payload>.self, from: data),
              envelope.equipment == M.equipmentID
        else { return nil }
        return envelope.payload
    }

    /// Peek the equipment ID without knowing the payload type.
    public static func equipmentID(of data: Data?) -> String? {
        struct IDOnly: Codable { let equipment: String }
        guard let data else { return nil }
        return (try? JSONDecoder().decode(IDOnly.self, from: data))?.equipment
    }
}
