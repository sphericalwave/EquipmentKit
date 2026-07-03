import XCTest
import SwiftUI
@testable import EquipmentKit

private enum StubEquipment: EquipmentModel {
    struct Payload: Codable, Equatable, Sendable {
        var weightKg: Double
    }
    static let equipmentID = "stub"
    static let displayName = "Stub"
    static let inputTitle = "Stub input"
    static func summary(_ p: Payload) -> String { "\(p.weightKg) kg" }
    @MainActor
    static func inputView(payload: Binding<Payload?>, suggested: Payload?) -> EmptyView { EmptyView() }
}

private enum OtherEquipment: EquipmentModel {
    struct Payload: Codable, Equatable, Sendable { var height: String }
    static let equipmentID = "other"
    static let displayName = "Other"
    static let inputTitle = "Other input"
    static func summary(_ p: Payload) -> String { p.height }
    @MainActor
    static func inputView(payload: Binding<Payload?>, suggested: Payload?) -> EmptyView { EmptyView() }
}

final class EquipmentKitTests: XCTestCase {

    func testPayloadRoundTrip() {
        let payload = StubEquipment.Payload(weightKg: 16)
        let data = EquipmentPayloadCodec.encode(StubEquipment.self, payload)
        XCTAssertNotNil(data)
        XCTAssertEqual(EquipmentPayloadCodec.decode(StubEquipment.self, from: data), payload)
    }

    func testNilPayloadEncodesToNil() {
        XCTAssertNil(EquipmentPayloadCodec.encode(StubEquipment.self, nil))
        XCTAssertNil(EquipmentPayloadCodec.decode(StubEquipment.self, from: nil))
    }

    func testWrongEquipmentIDRefusesToDecode() {
        let data = EquipmentPayloadCodec.encode(OtherEquipment.self, .init(height: "shoulder"))
        XCTAssertNil(EquipmentPayloadCodec.decode(StubEquipment.self, from: data))
    }

    func testMalformedDataDecodesToNil() {
        XCTAssertNil(EquipmentPayloadCodec.decode(StubEquipment.self, from: Data("junk".utf8)))
    }

    func testEquipmentIDPeek() {
        let data = EquipmentPayloadCodec.encode(StubEquipment.self, .init(weightKg: 12))
        XCTAssertEqual(EquipmentPayloadCodec.equipmentID(of: data), "stub")
        XCTAssertNil(EquipmentPayloadCodec.equipmentID(of: nil))
    }

    func testIsValidDefaultsToTrue() {
        XCTAssertTrue(StubEquipment.isValid(nil))
        XCTAssertTrue(StubEquipment.isValid(.init(weightKg: 0)))
    }
}
