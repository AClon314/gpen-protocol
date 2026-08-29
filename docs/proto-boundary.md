# Proto Boundary

`gpen` uses protobuf as the canonical format for:

- file storage
- cross-runtime transport
- sync/import/export payloads

It does **not** use protobuf as a byte-for-byte mirror of Zig structs or Blender DNA.

## Proto Side

The canonical schema lives in [protocol/gpen/v1.proto](/home/n/document/code/gpen/protocol/gpen/v1.proto:1), generated from the TypeSpec sources in [protocol/gpen/v1/](/home/n/document/code/gpen/protocol/gpen/v1/) via `tsp compile .`.

These parts belong in proto because they define the durable document state:

- document graph: `Document`, `DrawingSlot`, `LayerTreeNode`, `Layer`, `LayerGroup`
- timeline mapping: `Frame`, `KeyframeType`
- material slots: stable slot names, stroke/fill colors, line/dot/square mode, and durable holdout/visibility flags
- onion-skinning settings
- stroke and point content:
  - point position, radius, opacity, pressure, time, rotation, tilt, twist,
    pointer type, source timestamp, miter angle, vertex color, point flags,
    and Bezier/NURBS control data
  - stroke curve type, caps, softness, fill color/opacity, fill id, material
    index, stable stroke id, init time, resolution/order/knot settings, and
    aspect/UV attributes
  - an optional stroke anchor describing layer, viewport-CSS-pixel, or
    document-CSS-pixel coordinates and the transform into an iframe/document
- layer-tree adjacency, frame-end markers, active mask selection, and stable
  index/range references
- toolbar/tool settings as a separate `ToolbarState` message: persistent
  `bToolRef` identifiers, brush/pressure settings, eraser stroke/point target,
  disabled lasso descriptor, and keymap references
- stable references represented as ids, names, ranges, or indices; Blender
  pointers are converted to host-defined IDs or names and are never serialized
  as addresses

These fields are appropriate for both storage and transport because another runtime can reconstruct
the same editable document from them without depending on allocator layout, host pointers, or
Blender internals.

## Non-Proto Side

The following parts stay outside protobuf and should remain runtime-only or ABI-only:

- C ABI wrappers in [src/abi/c_api.zig](/home/n/document/code/gpen/src/abi/c_api.zig:1)
- WASM ABI wrappers in [src/abi/wasm.zig](/home/n/document/code/gpen/src/abi/wasm.zig:1)
- pointer/length headers, allocators, arena lifetime, `gp_*` exported functions
- intrusive pointers and linked-list layout from Blender DNA
- Blender runtime pointers like `Object *`, `Material *`, `runtime *`
- generic attribute storage implementation details
- caches and derived data:
  - bounds
  - triangulation / fills cache
  - texture matrices cache
  - user counts
  - dirty flags used only for recomputation
- live toolbar/DOM state: pointer capture, pointer arbitration, hover/cancel
  state, current viewport metrics, Dockview geometry, and panel focus

Those values are process-local implementation details. They can always be rebuilt from the proto
document plus host context.

## Translation Rule

Use this rule when deciding whether a field belongs in proto:

- Put it in proto when another process or another saved file needs it to reconstruct the same
  document semantics.
- Keep it out of proto when it only exists to speed up computation, manage ownership, or satisfy a
  specific ABI.

## Current Mapping Notes

- Blender `GreasePencilDrawing.geometry` is represented in `gpen` proto as explicit `Stroke` and
  `Point` messages, rather than as `CurvesGeometry + custom attributes`.
- Blender intrusive tree/list ownership becomes dense arrays plus indices and `IndexRange`; a
  group's range addresses the `Gpen.child_indices` adjacency vector so nested groups retain their
  immediate-child order.
- Runtime-only drawing bounds and dirty flags are intentionally excluded from proto even if the Zig
  in-memory model keeps equivalent concepts for processing convenience.
- `ToolbarState` is intentionally not a field of `Gpen`: document data, tool preferences/session
  state, and Dockview layout are separate persistence domains.
- A few editor-visible flags still remain in proto today because they affect user-facing document
  state; if needed later, they can be split into a separate session-state schema.
- `Layer.pass_index` / `Layer.tint_color` / `Layer.radius_offset` mirror the optional GP3
  layer-domain attributes `"pass_index"` / `"tint_color"` / `"radius_offset"`
  (grease_pencil_convert_legacy.cc:1104, grease_pencil.cc:2495/2511). A `tint_color` alpha of 0
  means "no tint" and a `radius_offset` of 0 means "no offset"; adapters may omit the underlying
  attributes when the defaults hold.
- `BrushSettings.aspect_ratio` stores the raw two-component legacy vector
  (`BrushGpencilSettings.aspect_ratio[2]`); the GP3 curve attribute stores only the x/y ratio, so
  Blender adapters divide (x / max(y, epsilon)) when converting. `Stroke.softness` is the inverse
  of the legacy `hardness` (1 - hardness), matching the GP3 conversion in
  grease_pencil_convert_legacy.cc:884.
- `GpencilVertexMode` renumbers the C `eGp_Vertex_Mode` values (C starts at 0) so the wire zero
  value stays an explicit unspecified sentinel; wire values must not be mapped 1:1 to the C enum.

## Required validation invariants

The protobuf and FlatBuffers schemas cannot express all cross-message constraints. Every codec and
adapter must validate these before accepting a document:

- `DrawingSlot` has exactly one of `drawing` and `reference`; a reference ID is a stable host ID,
  never a Blender pointer address.
- `Gpen.active_node_index` and a root node's `parent_index` use `0xffffffff` for “none”. A
  non-sentinel index must be within `Gpen.nodes`.
- Every `LayerTreeNode.item_index` addresses the matching `layers` or `groups` array, and every
  `LayerGroup.child_range` is within `Gpen.child_indices`; each listed child points to a node whose
  `parent_index` is that group.
- `Frame.is_end` is the normalized representation of Blender's `drawing_index == -1`; otherwise
  `drawing_index` must be within `Gpen.drawings`.
- `Matrix4x4F32.elements` has exactly 16 values. Pressure-curve inputs/outputs are finite and
  normalized; curve inputs are monotonic. Brush size is finite, satisfies
  `size_min <= size <= size_max`, and uses the declared CSS-pixel or Blender-unit diameter.
  Bezier handle types must be valid for Bezier curves, and NURBS order/knot data must be valid for
  NURBS curves (custom knot vectors are required only for `NURBS_KNOT_MODE_CUSTOM`).
- `Color4` is non-premultiplied scene-linear RGBA. CSS/sRGB toolbar values must be converted at
  the browser boundary before entering the protocol.
- Stroke IDs are non-empty and unique within a drawing. Stroke anchors use a finite transform and
  document CSS-pixel coordinates for persistent web attachments; current DPR/zoom must not replace
  the saved transform.
- The initial `ToolbarState` contains one tool of each of the five
  `ToolbarToolKind` roles, with exactly one enabled active ID; the lasso descriptor is valid only
  as a disabled tool in v1. Erase dissolve requests are rejected rather than silently downgraded
  to stroke/point erase.
- A non-empty `ToolbarTool.keymap_id` must reference a `KeyMap.idname` present in the same
  `ToolbarState.keymaps` array (or a host-registered builtin keymap); dangling keymap references
  are rejected.
