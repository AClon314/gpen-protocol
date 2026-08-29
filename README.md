# gpen-protocol

Versioned protocol schema for GPen persistence and cross-runtime transport.

## Layout

- `protocol/v1/*.tsp`: TypeSpec sources (source of truth, version-first layout)
  - `gpen.tsp`: persisted document, layer, frame, stroke, point, and web-anchor models
  - `keyMap.tsp`: Blender-like keymap definitions
  - `tool.tsp`: toolbar descriptors and brush/eraser/lasso settings
- `protocol/gpen/v1.proto`: generated protobuf schema (via `tsp compile .`)
- `schema/gpen/v1/model.fbs`: generated FlatBuffers schema (via `npm run build:fbs`)
- `generated/flatbuffers/gpen/v1.ts`: generated TypeScript accessor barrel (via `npm run build:ts`)
- `docs/proto-boundary.md`: notes about the protocol vs runtime ABI boundary and validation invariants

This repo is split out locally from the main `gpen` workspace and intentionally
stays independent from any single Zig, JS, or Python host implementation.

## Licensing

`gpen-protocol` is publicly available under Apache License 2.0 so the wire
format and schema can be reused as an open communication standard across
different implementations. `npm run build` regenerates the protobuf, FlatBuffers,
and TypeScript accessor layers; do not hand-edit any of those generated outputs.
