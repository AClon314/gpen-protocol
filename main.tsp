/**
 * GPen protocol — TypeSpec entrypoint.
 *
 * TypeSpec counterpart of the protobuf schemas in `protocol/`:
 * - `protocol/gpen/v1/curve.tsp`  <- `protocol/gpen/v1/curve.proto`
 * - `protocol/gpen/v1/gpen.tsp`   <- `protocol/gpen/v1/gpen.proto`
 * - `protocol/gpen/v1/keyMap.tsp` <- `protocol/gpen/v1/keyMap.proto`
 *
 * Unlike protobuf, TypeSpec supports model inheritance, so the C struct
 * composition of the Blender sources (`../vendor/upbge-blender/`) is
 * preserved: `Layer`/`LayerGroup` extend `LayerTreeNode`,
 * `Drawing`/`DrawingReference` extend `DrawingBase`.
 */
import "./protocol/gpen/v1/curve.tsp";
import "./protocol/gpen/v1/gpen.tsp";
import "./protocol/gpen/v1/keyMap.tsp";
