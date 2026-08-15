/**
 * Canonical TypeSpec schema for persisted and cross-runtime curve enums.
 *
 * This is the TypeSpec counterpart of `protocol/gpen/v1/curve.proto`. Enum
 * values match the proto contract; C sources under `../vendor/upbge-blender/`
 * are referenced per type.
 */
namespace gpen.v1;

/**
 * Type of curve used for a stroke.
 *
 * C source: upbge-blender/makesdna/DNA_curves_types.h:29
 * (`enum CurveType : int8_t`).
 */
enum CurveType {
  CURVE_TYPE_CATMULL_ROM: 0,
  CURVE_TYPE_POLY: 1,
  CURVE_TYPE_BEZIER: 2,
  CURVE_TYPE_NURBS: 3,
}

/**
 * Keyframe type, used to render different colored keys.
 *
 * C source: upbge-blender/makesdna/DNA_curve_enums.h:229
 * (`enum eBezTriple_KeyframeType : char`).
 *
 * Note: C also defines BEZT_KEYTYPE_GENERATED = 5 (a key set by automatic
 * helper tools); it is not part of the current serialization contract.
 */
enum KeyframeType {
  KEYFRAME_TYPE_KEYFRAME: 0, // BEZT_KEYTYPE_KEYFRAME
  KEYFRAME_TYPE_EXTREME: 1, // BEZT_KEYTYPE_EXTREME
  KEYFRAME_TYPE_BREAKDOWN: 2, // BEZT_KEYTYPE_BREAKDOWN
  KEYFRAME_TYPE_JITTER: 3, // BEZT_KEYTYPE_JITTER
  KEYFRAME_TYPE_MOVE_HOLD: 4, // BEZT_KEYTYPE_MOVEHOLD
}
