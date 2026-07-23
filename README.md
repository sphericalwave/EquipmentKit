# EquipmentKit

The contract between a set-logging UI and a piece of training equipment. An equipment
package (ClubbellKit, KettlebellKit, ...) describes what gets recorded per set
(`Payload`), how the athlete enters it (`InputView`), and how a recorded payload reads
back in history (`summary`). Payloads persist as JSON `Data` in the host app's own
store — EquipmentKit has no persistence opinion.

## Requirements

- iOS 17+ / macOS 14+
- Swift 5.9+

## Installation

```swift
.package(url: "https://github.com/sphericalwave/EquipmentKit.git", branch: "main")
```

## Overview

- `EquipmentModel` — the protocol an equipment package conforms to
- `EquipmentPayloadCodec` — encodes/decodes a payload to/from the persisted JSON `Data`

## Dependencies

None.
