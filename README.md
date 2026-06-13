# gpen-protocol

Versioned protocol schema for GPen persistence and cross-runtime transport.

## Layout

- `protocol/gpen/v1`: canonical serialized document schema
- `docs/proto-boundary.md`: notes about the protocol vs runtime ABI boundary

This repo is split out locally from the main `gpen` workspace and intentionally
stays independent from any single Zig, JS, or Python host implementation.

## Licensing

`gpen-protocol` is publicly available under Apache License 2.0 so the wire
format and schema can be reused as an open communication standard across
different implementations.
