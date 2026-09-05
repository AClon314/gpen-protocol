/**
 * GPen protocol — TypeSpec entrypoint (source of truth).
 *
 * The protobuf schema is generated, not hand-maintained:
 *
 *   tsp compile .            # regenerates protocol/gpen/v1.proto
 *
 * Layout (version-first, one global version line for the whole protocol):
 * - `protocol/v1/*.tsp`  — v1 sources (curve enums, document models, keymaps,
 *   toolbar/tool settings)
 * - `protocol/gpen/v1.proto` — generated protobuf (path follows the
 *   `gpen.v1` protobuf package, not the TypeSpec source layout)
 * - `schema/gpen/v1/model.fbs` and `generated/flatbuffers/` — generated
 *   FlatBuffers schema/accessors; run `npm run build` to regenerate all layers
 *
 * TypeSpec composition preserves the C struct embedding of the Blender
 * sources (`../vendor/upbge-blender/`): `Layer`/`LayerGroup` compose
 * `LayerTreeNode`, `Drawing`/`DrawingReference` compose `DrawingBase`.
 * The generated proto flattens these hierarchies (protobuf has no
 * inheritance). Field numbers are pinned with `@field` decorators. `ToolbarState`
 * remains independently usable and is also embedded in `Gpen.toolbar_state`; the
 * rebuildable `WorkspaceUi` is embedded in `Gpen.workspace_ui`.
 */
import "./protocol/v1/curve.tsp";
import "./protocol/v1/math.tsp";
import "./protocol/v1/material.tsp";
import "./protocol/v1/workspace.tsp";
import "./protocol/v1/gpen/gpen.tsp";
import "./protocol/v1/keyMap.tsp";
import "./protocol/v1/brush.tsp";
