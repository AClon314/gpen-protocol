/**
 * Canonical TypeSpec schema for persisted and cross-runtime gpen Gpens.
 *
 * This is the TypeSpec counterpart of `protocol/gpen/v1/gpen.proto`: a
 * serialization contract, not a byte-for-byte mirror of the C in-memory
 * layout. ABI-specific details such as packed flags, tagged unions, slices,
 * and sentinel defaults are normalized here so storage, transport, and future
 * host integrations can share one stable definition.
 *
 * C source references point into the checked-in Blender sources under
 * `../vendor/upbge-blender/`.
 *
 * Compared to the proto schema, TypeSpec inheritance restores the struct
 * composition of the original C code (protobuf has no inheritance, so proto
 * had to duplicate shared fields):
 *
 * - `LayerTreeNode` is the base of both `Layer` and `LayerGroup`, mirroring
 *   `GreasePencilLayerTreeNode` embedded in `GreasePencilLayer` /
 *   `GreasePencilLayerTreeGroup` (DNA_grease_pencil_types.h:313). Fields that
 *   proto duplicated (`name`, `flags`, `color`, ...) are now inherited once.
 *   Group-only members (`child_range`, `color_tag`) live on `LayerGroup`,
 *   matching the C layout.
 * - `DrawingBase` is the base of both `Drawing` and `DrawingReference`,
 *   mirroring `GreasePencilDrawingBase` embedded in `GreasePencilDrawing` /
 *   `GreasePencilDrawingReference` (DNA_grease_pencil_types.h:205). The
 *   proto `DrawingSlot` `oneof payload` is expressed as the
 *   `DrawingSlotPayload` union.
 *
 * See docs/proto-boundary.md for the storage/transport boundary rules.
 */
import "./curve.tsp";

namespace gpen.v1;

/**
 * Vector of three floats.
 *
 * C source: upbge-blender/makesdna/DNA_vec_types.h:39 (`struct vec3f`).
 */
model Vec3 {
  x: float32;
  y: float32;
  z: float32;
}

/**
 * RGBA color.
 *
 * C source: upbge-blender/blenlib/BLI_color_types.hh:217. Blender has no
 * plain `Color4` struct; the closest equivalents are the `ColorRGBA` template
 * (line 89) and the concrete aliases such as `ColorSceneLinear4f` /
 * `ColorTheme4f` declared around line 217. `Color4` is the normalized form
 * used by this contract.
 */
model Color4 {
  r: float32;
  g: float32;
  b: float32;
  a: float32;
}

/**
 * Index range over a dense array, `[start, start + len)`.
 *
 * C source: upbge-blender/blenlib/BLI_index_range.hh:54 (`class IndexRange`).
 * Note: C stores `int64_t start_` / `int64_t size_`; this contract
 * normalizes both to uint32.
 */
model IndexRange {
  start: uint32;
  len: uint32;
}

/**
 * Stroke point flags.
 *
 * C source: upbge-blender/makesdna/DNA_gpencil_legacy_types.h:24
 * (`enum eGPDspoint_Flag`). C only defines GP_SPOINT_SELECT (1 << 0) and
 * GP_SPOINT_TAG (1 << 1); `locked` and `filled` are normalized editor state
 * without a direct C bit.
 */
model PointFlags {
  selected: boolean;
  locked: boolean;
  filled: boolean;
}

/**
 * A stroke point.
 *
 * C source: upbge-blender/makesdna/DNA_gpencil_legacy_types.h:308
 * (`struct bGPDspoint`), normalized against the modern grease-pencil
 * CurvesGeometry attributes (radius, opacity, vertex_color). See
 * docs/proto-boundary.md.
 */
model Point {
  x: float32;
  y: float32;
  z: float32;
  radius: float32;
  opacity: float32;
  pressure: float32;
  time: float32;
  rotation: float32;
  vertex_color: Color4;
  flags: PointFlags;
}

/**
 * Cap mode for each stroke extreme.
 *
 * C source: upbge-blender/makesdna/DNA_grease_pencil_types.h:49
 * (`enum GreasePencilStrokeCapType : int8_t`, C names GP_STROKE_CAP_ROUND /
 * GP_STROKE_CAP_FLAT; legacy `eGPDstroke_Caps` at
 * DNA_gpencil_legacy_types.h:104).
 */
enum StrokeCapType {
  STROKE_CAP_TYPE_ROUND: 0,
  STROKE_CAP_TYPE_FLAT: 1,
}

/**
 * Stroke flags.
 *
 * C source: upbge-blender/makesdna/DNA_gpencil_legacy_types.h:71
 * (`enum eGPDstroke_Flag`). `cyclic` maps to GP_STROKE_CYCLIC (1 << 7) and
 * `selected` to GP_STROKE_SELECT (1 << 3); `hidden` and `fill_visible` are
 * normalized flags without a direct C bit.
 */
model StrokeFlags {
  cyclic: boolean;
  selected: boolean;
  hidden: boolean;
  fill_visible: boolean;
}

/**
 * A stroke: the simplified version of the curve drawn by the user in one
 * mouse-down -> mouse-up operation.
 *
 * C source: upbge-blender/makesdna/DNA_gpencil_legacy_types.h:458
 * (`struct bGPDstroke`), normalized against the modern grease-pencil
 * CurvesGeometry attributes (`softness`, `fill_id`). See
 * docs/proto-boundary.md.
 *
 * C field mapping: material_index = mat_nr, start_cap/end_cap = caps[2],
 * fill_color = vert_color_fill[4], fill_id = "fill_id" curve attribute.
 */
model Stroke {
  points: Point[];
  curve_type: CurveType;
  material_index: uint32;
  start_cap: StrokeCapType;
  end_cap: StrokeCapType;
  softness: float32;
  fill_color: Color4;
  fill_id: uint32;
  flags: StrokeFlags;
}

/**
 * Type of drawing data (`GreasePencilDrawingBase.type`).
 *
 * C source: upbge-blender/makesdna/DNA_grease_pencil_types.h:64
 * (`enum GreasePencilDrawingType : int8_t`).
 */
enum DrawingType {
  GP_DRAWING: 0,
  GP_DRAWING_REFERENCE: 1,
}

/**
 * Base class for drawings and drawing references, mirroring
 * `struct GreasePencilDrawingBase`.
 *
 * C source: upbge-blender/makesdna/DNA_grease_pencil_types.h:205.
 *
 * The C `flag` member (`GreasePencilDrawingBaseFlag`, line 72) is reserved
 * but defines no bits yet (TODO in C) and is therefore omitted. The `type`
 * discriminator is redundant with the `DrawingSlotPayload` union variant; C
 * defaults it to GP_DRAWING, so readers of proto-era data (which has no
 * explicit type field) should treat a missing value as GP_DRAWING and trust
 * the union variant for dispatch.
 */
model DrawingBase {
  type: DrawingType;
}

/**
 * A grease pencil drawing is a set of strokes.
 *
 * C source: upbge-blender/makesdna/DNA_grease_pencil_types.h:221
 * (`struct GreasePencilDrawing`). C stores the stroke data as
 * `CurvesGeometry` plus custom attributes; this contract normalizes it to
 * explicit `Stroke`/`Point` messages (see docs/proto-boundary.md).
 */
model Drawing extends DrawingBase {
  strokes: Stroke[];
}

/**
 * A reference to another GreasePencil data-block.
 *
 * C source: upbge-blender/makesdna/DNA_grease_pencil_types.h:237
 * (`struct GreasePencilDrawingReference`). If the referenced data-block has
 * multiple drawings, this reference covers all of them sequentially (see the
 * note on `GreasePencilLayer->frames()` in C).
 */
model DrawingReference extends DrawingBase {
  id_reference: uint64;
}

/**
 * Payload of a drawing slot.
 *
 * Replaces the proto `oneof payload` (and, in C, the
 * `GreasePencilDrawingBase.type` discriminator together with pointer
 * casting).
 */
union DrawingSlotPayload {
  drawing: Drawing,
  reference: DrawingReference,
}

/**
 * One entry of the drawings array: either an owned drawing or a reference to
 * a drawing in another data-block.
 *
 * C source: upbge-blender/makesdna/DNA_grease_pencil_types.h:205 — C stores
 * `GreasePencil->drawing_array` as an array of `GreasePencilDrawingBase *`.
 */
model DrawingSlot {
  payload: DrawingSlotPayload;
}

/**
 * Frame flags.
 *
 * C source: upbge-blender/makesdna/DNA_grease_pencil_types.h:81
 * (`enum GreasePencilFrameFlag`).
 */
model FrameFlags {
  selected: boolean; // GP_FRAME_SELECTED (1 << 0)
  implicit_hold: boolean; // GP_FRAME_IMPLICIT_HOLD (1 << 1)
}

/**
 * A single keyframe in the timeline; references a drawing by index into the
 * drawings array.
 *
 * C source: upbge-blender/makesdna/DNA_grease_pencil_types.h:255
 * (`struct GreasePencilFrame`).
 *
 * Note: C stores frames in a `Map<int, GreasePencilFrame>` keyed by frame
 * number; the map key is materialized as `frame_number` here. When set, the
 * frame is implicitly held until the next frame (fixed duration, see
 * `implicit_hold`).
 */
model Frame {
  frame_number: int32;
  drawing_index: uint32;
  type: KeyframeType;
  flags: FrameFlags;
}

/**
 * Layer mask flags.
 *
 * C source: upbge-blender/makesdna/DNA_grease_pencil_types.h:97
 * (`enum GreasePencilLayerMaskFlag`).
 */
model LayerMaskFlags {
  hidden: boolean; // GP_LAYER_MASK_HIDE (1 << 0)
  inverted: boolean; // GP_LAYER_MASK_INVERT (1 << 1)
}

/**
 * A layer mask stores the name of a layer used as the mask.
 *
 * C source: upbge-blender/makesdna/DNA_grease_pencil_types.h:295
 * (`struct GreasePencilLayerMask`). C list pointers (next/prev) are omitted.
 */
model LayerMask {
  layer_name: string;
  flags: LayerMaskFlags;
}

/**
 * Layer blending modes (`GreasePencilLayer.blend_mode`).
 *
 * C source: upbge-blender/makesdna/DNA_grease_pencil_types.h:106
 * (`enum GreasePencilLayerBlendMode : int8_t`).
 */
enum LayerBlendMode {
  LAYER_BLEND_MODE_NONE: 0,
  LAYER_BLEND_MODE_HARDLIGHT: 1,
  LAYER_BLEND_MODE_ADD: 2,
  LAYER_BLEND_MODE_SUBTRACT: 3,
  LAYER_BLEND_MODE_MULTIPLY: 4,
  LAYER_BLEND_MODE_DIVIDE: 5,
}

/**
 * Flags for layer tree nodes (`GreasePencilLayerTreeNode.flag`).
 *
 * C source: upbge-blender/makesdna/DNA_grease_pencil_types.h:128
 * (`enum GreasePencilLayerTreeNodeFlag`).
 */
model LayerFlags {
  hidden: boolean; // GP_LAYER_TREE_NODE_HIDE (1 << 0)
  locked: boolean; // GP_LAYER_TREE_NODE_LOCKED (1 << 1)
  selected: boolean; // GP_LAYER_TREE_NODE_SELECT (1 << 2)
  muted: boolean; // GP_LAYER_TREE_NODE_MUTE (1 << 3)
  use_lights: boolean; // GP_LAYER_TREE_NODE_USE_LIGHTS (1 << 4)
  hide_onion_skin: boolean; // GP_LAYER_TREE_NODE_HIDE_ONION_SKINNING (1 << 5)
  expanded: boolean; // GP_LAYER_TREE_NODE_EXPANDED (1 << 6)
  hide_masks: boolean; // GP_LAYER_TREE_NODE_HIDE_MASKS (1 << 7)
  disable_masks_in_viewlayer: boolean; // GP_LAYER_TREE_NODE_DISABLE_MASKS_IN_VIEWLAYER (1 << 8)
  ignore_locked_materials: boolean; // GP_LAYER_TREE_NODE_IGNORE_LOCKED_MATERIALS (1 << 9)
}

/**
 * Layer parent object (and optional bone).
 *
 * C source: upbge-blender/makesdna/DNA_grease_pencil_types.h:344 —
 * `GreasePencilLayer.parent` (`struct Object *`, can be an armature, in
 * which case `parsubstr` is the bone name) mapped to `object_name` /
 * `bone_name`.
 */
model LayerParent {
  object_name: string;
  bone_name: string;
}

/**
 * Layer transform UI settings.
 *
 * C source: upbge-blender/makesdna/DNA_grease_pencil_types.h:344 —
 * `GreasePencilLayer.translation[3]` / `rotation[3]` / `scale[3]` (C default
 * scale = {1, 1, 1}). These should *not* be used to do any computation in C;
 * use the `bke::greasepencil::Layer` wrapper functions instead.
 */
model Transform {
  translation: Vec3;
  rotation: Vec3;
  scale: Vec3;
}

/**
 * Row-major matrix with exactly 16 elements.
 *
 * C source: upbge-blender/makesdna/DNA_vec_types.h:60 (`struct mat4x4f`,
 * `float value[4][4]`, row-major). Used for
 * `GreasePencilLayer.parentinv[4][4]`: the inverse of the parent at
 * parenting time ("keep transform").
 */
model Matrix4x4F32 {
  elements: float32[];
}

/**
 * Icon color tag for layer groups.
 *
 * C source: upbge-blender/makesdna/DNA_grease_pencil_types.h:142
 * (`enum GroupColorTag : int8_t`).
 *
 * Note: C starts at LAYERGROUP_COLOR_NONE = -1 with LAYERGROUP_COLOR_01 = 0;
 * the proto contract renumbers to non-negative values (NONE = 0,
 * COLOR_01 = 1, ..., COLOR_08 = 8). Wire values must NOT be mapped 1:1 to
 * the C enum.
 */
enum GroupColorTag {
  GROUP_COLOR_TAG_NONE: 0,
  GROUP_COLOR_TAG_COLOR_01: 1,
  GROUP_COLOR_TAG_COLOR_02: 2,
  GROUP_COLOR_TAG_COLOR_03: 3,
  GROUP_COLOR_TAG_COLOR_04: 4,
  GROUP_COLOR_TAG_COLOR_05: 5,
  GROUP_COLOR_TAG_COLOR_06: 6,
  GROUP_COLOR_TAG_COLOR_07: 7,
  GROUP_COLOR_TAG_COLOR_08: 8,
}

/**
 * Type of layer tree node.
 *
 * C source: upbge-blender/makesdna/DNA_grease_pencil_types.h:120
 * (`enum GreasePencilLayerTreeNodeType : int8_t`, C names
 * GP_LAYER_TREE_LEAF / GP_LAYER_TREE_GROUP).
 */
enum LayerTreeNodeKind {
  LAYER_TREE_NODE_KIND_LAYER: 0,
  LAYER_TREE_NODE_KIND_GROUP: 1,
}

/**
 * Base of the layer tree: a single node, shared by `Layer` (leaf) and
 * `LayerGroup` (group), mirroring `struct GreasePencilLayerTreeNode` embedded
 * in both derived structs.
 *
 * C source: upbge-blender/makesdna/DNA_grease_pencil_types.h:313.
 *
 * C keeps an intrusive tree (next/prev/parent pointers, children ListBase);
 * this contract flattens it to dense arrays plus indices:
 *
 * - `item_index` indexes into `Gpen.layers` / `Gpen.groups` (the leaf or
 *   group payload of this node);
 * - `parent_index` indexes into `Gpen.nodes`; uses 0xffffffff to mean "no
 *   parent" (root), matching the current Zig sentinel — C uses a NULL
 *   `parent` pointer;
 * - the children list of groups is expressed as `LayerGroup.child_range`
 *   (index range into `Gpen.nodes`).
 */
model LayerTreeNode {
  name: string;
  type: LayerTreeNodeKind;
  item_index: uint32;
  parent_index: uint32;

  /** Channel color for dope-sheet (C: `float color[3]`). */
  color: Vec3;

  flags: LayerFlags;
}

/**
 * A grease pencil layer: a collection of drawings mapped to a specific time
 * on the timeline.
 *
 * C source: upbge-blender/makesdna/DNA_grease_pencil_types.h:344
 * (`struct GreasePencilLayer`, embeds `GreasePencilLayerTreeNode base`).
 *
 * Compared to the proto `Layer` message, `name` and `flags` are no longer
 * duplicated: they are inherited from `LayerTreeNode`. C-only fields omitted:
 * `frames_storage` (serialized as `frames`), `active_mask_index` (editor
 * state), `runtime` pointer.
 */
model Layer extends LayerTreeNode {
  frames: Frame[];
  masks: LayerMask[];
  blend_mode: LayerBlendMode;
  opacity: float32;
  parent: LayerParent;
  transform: Transform;
  parent_inverse: Matrix4x4F32;
  view_layer_name: string;
}

/**
 * A grease pencil layer group: a named container of layer tree nodes.
 *
 * C source: upbge-blender/makesdna/DNA_grease_pencil_types.h:388
 * (`struct GreasePencilLayerTreeGroup`, embeds a `GreasePencilLayerTreeNode`
 * base).
 *
 * Compared to the proto `LayerTreeNode`, `child_range` and `color_tag` live
 * on the group only, matching the C layout (children ListBase, `color_tag`).
 */
model LayerGroup extends LayerTreeNode {
  child_range: IndexRange;
  color_tag: GroupColorTag;
}

/**
 * One material slot of the grease pencil data-block.
 *
 * C source: upbge-blender/makesdna/DNA_grease_pencil_types.h:441 —
 * `GreasePencil.material_array` (array of `struct Material *` with
 * `material_array_num` entries).
 */
model MaterialSlot {
  name: string;
}

/**
 * Onion skinning mode.
 *
 * C source: upbge-blender/makesdna/DNA_grease_pencil_types.h:167
 * (`enum GreasePencilOnionSkinningMode : int8_t`).
 */
enum OnionSkinningMode {
  ONION_SKINNING_MODE_ABSOLUTE: 0,
  ONION_SKINNING_MODE_RELATIVE: 1,
  ONION_SKINNING_MODE_SELECTED: 2,
}

/**
 * Onion skinning flags.
 *
 * C source: upbge-blender/makesdna/DNA_grease_pencil_types.h:173
 * (`enum GreasePencilOnionSkinningFlag : uint8_t`).
 */
model OnionSkinningFlags {
  use_custom_colors: boolean; // GP_ONION_SKINNING_USE_CUSTOM_COLORS (1 << 0)
  use_fade: boolean; // GP_ONION_SKINNING_USE_FADE (1 << 1)
  show_loop: boolean; // GP_ONION_SKINNING_SHOW_LOOP (1 << 2)
}

/**
 * Onion skinning filter per keyframe type.
 *
 * C source: upbge-blender/makesdna/DNA_grease_pencil_types.h:188
 * (`enum GreasePencilOnionSkinningFilter : uint8_t`).
 * Note: the order matches `eBezTriple_KeyframeType` (DNA_curve_enums.h:229).
 */
model OnionSkinningFilter {
  keyframe: boolean; // GP_ONION_SKINNING_FILTER_KEYTYPE_KEYFRAME (1 << 0)
  extreme: boolean; // GP_ONION_SKINNING_FILTER_KEYTYPE_EXTREME (1 << 1)
  breakdown: boolean; // GP_ONION_SKINNING_FILTER_KEYTYPE_BREAKDOWN (1 << 2)
  jitter: boolean; // GP_ONION_SKINNING_FILTER_KEYTYPE_JITTER (1 << 3)
  move_hold: boolean; // GP_ONION_SKINNING_FILTER_KEYTYPE_MOVEHOLD (1 << 4)
}

/**
 * Per data-block grease pencil onion skinning settings.
 *
 * C source: upbge-blender/makesdna/DNA_grease_pencil_types.h:409
 * (`struct GreasePencilOnionSkinningSettings`).
 *
 * Note: C uses int16_t frame counts and float[3] colors; the contract
 * normalizes to int32 and `Color4`.
 */
model OnionSkinningSettings {
  opacity: float32;
  mode: OnionSkinningMode;
  flags: OnionSkinningFlags;
  filter: OnionSkinningFilter;
  num_frames_before: int32;
  num_frames_after: int32;
  color_before: Color4;
  color_after: Color4;
}

/**
 * Flags of the grease pencil data-block (`GreasePencil.flag`).
 *
 * C source: upbge-blender/makesdna/DNA_grease_pencil_types.h:157
 * (`enum GreasePencilFlag`).
 */
model GpenFlags {
  anim_channels_expanded: boolean; // GREASE_PENCIL_ANIM_CHANNEL_EXPANDED (1 << 0)
  autolock_layers: boolean; // GREASE_PENCIL_AUTOLOCK_LAYERS (1 << 1)
  stroke_order_3d: boolean; // GREASE_PENCIL_STROKE_ORDER_3D (1 << 2)
}

/**
 * The grease pencil data-block — saved file.
 *
 * C source: upbge-blender/makesdna/DNA_grease_pencil_types.h:441
 * (`struct GreasePencil`).
 *
 * C stores a single layer tree rooted at `root_group_ptr`; this contract
 * splits it into dense arrays: `nodes` (tree structure, both node kinds),
 * `layers` (leaf payloads) and `groups` (group payloads), cross-referenced
 * by `LayerTreeNode.item_index` / `parent_index` and
 * `LayerGroup.child_range`.
 *
 * C-only fields omitted: `id`, `adt`, `layers_data_legacy`,
 * `attribute_storage`, `vertex_group_names`, `runtime`.
 */
model Gpen {
  drawings: DrawingSlot[];
  nodes: LayerTreeNode[];
  layers: Layer[];
  groups: LayerGroup[];
  materials: MaterialSlot[];

  /** Uses 0xffffffff to mean "no active node", matching the current Zig sentinel (C: NULL `active_node` pointer). */
  active_node_index: uint32;

  onion_skinning_settings: OnionSkinningSettings;
  flags: GpenFlags;
}
