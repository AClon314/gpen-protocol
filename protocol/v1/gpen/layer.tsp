/**
 * 图层树、图层遮罩和图层组定义。
 *
 * 本文件是 gpen v1 TypeSpec 源文件的一部分；protobuf 由 TypeSpec 生成。
 */
import "@typespec/protobuf";

using TypeSpec.Protobuf;

@package({
  name: "gpen.v1",
})
namespace gpen.v1 {
  /**
   * Layer mask flags.
   *
   * C source: upbge-blender/makesdna/DNA_grease_pencil_types.h:97
   * (`enum GreasePencilLayerMaskFlag`).
   */
  model LayerMaskFlags {
    @field(1) hidden: boolean; // GP_LAYER_MASK_HIDE (1 << 0)
    @field(2) inverted: boolean; // GP_LAYER_MASK_INVERT (1 << 1)
  }

  /**
   * A layer mask stores the name of a layer used as the mask.
   *
   * C source: upbge-blender/makesdna/DNA_grease_pencil_types.h:295
   * (`struct GreasePencilLayerMask`). C list pointers (next/prev) are
   * omitted.
   */
  model LayerMask {
    @field(1) layer_name: string;
    @field(2) flags: LayerMaskFlags;
  }

  /**
   * Layer blending modes (`GreasePencilLayer.blend_mode`).
   *
   * C source: upbge-blender/makesdna/DNA_grease_pencil_types.h:106
   * (`enum GreasePencilLayerBlendMode : int8_t`).
   */
  enum LayerBlendMode {
    LAYER_BLEND_MODE_NONE_UNSPECIFIED: 0,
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
    @field(1) hidden: boolean; // GP_LAYER_TREE_NODE_HIDE (1 << 0)
    @field(2) locked: boolean; // GP_LAYER_TREE_NODE_LOCKED (1 << 1)
    @field(3) selected: boolean; // GP_LAYER_TREE_NODE_SELECT (1 << 2)
    @field(4) muted: boolean; // GP_LAYER_TREE_NODE_MUTE (1 << 3)
    @field(5) use_lights: boolean; // GP_LAYER_TREE_NODE_USE_LIGHTS (1 << 4)
    @field(6) hide_onion_skin: boolean; // GP_LAYER_TREE_NODE_HIDE_ONION_SKINNING (1 << 5)
    @field(7) expanded: boolean; // GP_LAYER_TREE_NODE_EXPANDED (1 << 6)
    @field(8) hide_masks: boolean; // GP_LAYER_TREE_NODE_HIDE_MASKS (1 << 7)
    @field(9) disable_masks_in_viewlayer: boolean; // GP_LAYER_TREE_NODE_DISABLE_MASKS_IN_VIEWLAYER (1 << 8)
    @field(10) ignore_locked_materials: boolean; // GP_LAYER_TREE_NODE_IGNORE_LOCKED_MATERIALS (1 << 9)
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
    @field(1) object_name: string;
    @field(2) bone_name: string;
  }

  /**
   * Icon color tag for layer groups.
   *
   * C source: upbge-blender/makesdna/DNA_grease_pencil_types.h:142
   * (`enum GroupColorTag : int8_t`).
   *
   * Note: C starts at LAYERGROUP_COLOR_NONE = -1 with LAYERGROUP_COLOR_01 =
   * 0; the contract renumbers to non-negative values (NONE = 0, COLOR_01 =
   * 1, ..., COLOR_08 = 8). Wire values must NOT be mapped 1:1 to the C enum.
   */
  enum GroupColorTag {
    GROUP_COLOR_TAG_NONE_UNSPECIFIED: 0,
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
    LAYER_TREE_NODE_KIND_LAYER_UNSPECIFIED: 0,
    LAYER_TREE_NODE_KIND_GROUP: 1,
  }

  /**
   * Base of the layer tree: a single node, shared by `Layer` (leaf) and
   * `LayerGroup` (group), mirroring `struct GreasePencilLayerTreeNode`
   * embedded in both derived structs.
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
   *   (index range into `Gpen.child_indices`, an adjacency vector containing
   *   immediate child node indices in C list order).
   *
   * A range directly into `Gpen.nodes` is insufficient for nested groups:
   * descendants would interrupt the immediate-child list. The separate
   * adjacency vector preserves both nesting and sibling order.
   */
  model LayerTreeNode {
    @field(1) name: string;
    @field(2) type: LayerTreeNodeKind;
    @field(3) item_index: uint32;
    @field(4) parent_index: uint32;

    /** Channel color for dope-sheet (C: `float color[3]`). */
    @field(5) color: Vec3;

    @field(6) flags: LayerFlags;
  }

  /**
   * MIME type for a layer's semantic content. The enum values map to the
   * MIME strings used by the Blender/browser adapters.
   */
  enum MimeType {
    /** Semantic MIME string `text/html`; identifies a web/page layer. */
    MIME_TYPE_TEXT_HTML_UNSPECIFIED: 0,
    /** Semantic MIME string `application/gpen`; identifies a drawing layer. */
    MIME_TYPE_APPLICATION_GPEN: 1,
  }

  /**
   * Rendering backend for a layer. This is independent of the layer semantic
   * type: `js` is the default DOM/SVG backend, while `wgpu` is reserved for
   * the future gpen-zig GPU backend.
   */
  enum RenderBy {
    /** Semantic backend string `js`; default DOM/SVG rendering backend. */
    RENDER_BY_JS_UNSPECIFIED: 0,
    /** Semantic backend string `wgpu`; future gpen-zig GPU backend. */
    RENDER_BY_WEBGPU: 1,
  }

  // 待定 (pending, do not expand scope without a separate decision): if
  // messages other than `Layer` (e.g. `LayerTreeNode`, `LayerGroup`, or
  // `WorkspaceUi`) also need to express "web page layer vs drawing layer",
  // the suggested approach is to append a field reusing `MimeType` (and
  // `RenderBy` where a backend choice is needed) and mark it `@custom_prop`
  // like `Layer.mime_type` / `Layer.render_by`. No field has been added to
  // those messages in this phase.

  /**
   * A grease pencil layer: a collection of drawings mapped to a specific
   * time on the timeline.
   *
   * C source: upbge-blender/makesdna/DNA_grease_pencil_types.h:344
   * (`struct GreasePencilLayer`, embeds `GreasePencilLayerTreeNode base`).
   *
   * Compared to the old proto `Layer` message, `name` and `flags` are no
   * longer hand-duplicated: they are defined once in `LayerTreeNode` and
   * composed in via `model is`. C-only fields omitted: `frames_storage`
   * (serialized as `frames`) and the `runtime` pointer. The editor's active
   * mask selection is retained because the layer panel needs it to restore
   * the editable document state.
   *
   * Note: the generated proto message is flattened (protobuf has no
   * inheritance): fields 1-6 come from `LayerTreeNode`, fields 7+ are local.
   */
  model Layer is LayerTreeNode {
    @field(7) frames: Frame[];
    @field(8) masks: LayerMask[];
    @field(9) blend_mode: LayerBlendMode;
    @field(10) opacity: float32;
    @field(11) parent: LayerParent;
    @field(12) transform: Transform;
    @field(13) parent_inverse: Matrix4x4F32;
    @field(14) view_layer_name: string;
    @field(15) active_mask_index: uint32;

    /**
     * Render pass index (legacy `bGPDlayer.pass_index`; the GP3 layer-domain
     * attribute `"pass_index"`, written by
     * grease_pencil_convert_legacy.cc:1104).
     */
    @field(16) pass_index: uint32;

    /**
     * Layer tint color (GP3 layer-domain attribute `"tint_color"`, applied to
     * stroke and fill colors during evaluation, see grease_pencil.cc:2511).
     * An alpha of 0 means "no tint".
     */
    @field(17) tint_color: Color4;

    /**
     * Radius offset added to every point radius of the layer's drawings
     * (GP3 layer-domain attribute `"radius_offset"`, grease_pencil.cc:2495).
     * A value of 0 means "no offset".
     */
    @field(18) radius_offset: float32;

    /**
     * MIME type of the layer's semantic content: `text/html` for a web/page
     * layer or `application/gpen` for a drawing layer. This will be written to
     * the `bpy` custom-property portion during later Blender import/export
     * (会写入 bpy custom_property 部分).
     */
    @field(19) @custom_prop mime_type: MimeType;

    /**
     * Rendering backend: `js` for the default DOM/SVG backend or `wgpu` for
     * the future gpen-zig GPU backend. This is separate from the layer
     * semantic type. This will be written to the `bpy` custom-property
     * portion during later Blender import/export (会写入 bpy custom_property 部分).
     */
    @field(20) @custom_prop render_by: RenderBy;
  }

  /**
   * A grease pencil layer group: a named container of layer tree nodes.
   *
   * C source: upbge-blender/makesdna/DNA_grease_pencil_types.h:388
   * (`struct GreasePencilLayerTreeGroup`, embeds a `GreasePencilLayerTreeNode`
   * base).
   *
   * Compared to the old proto `LayerTreeNode`, `child_range` and `color_tag`
   * live on the group only, matching the C layout (children ListBase,
   * `color_tag`). `child_range` addresses the owning `Gpen.child_indices`
   * adjacency vector rather than the node array itself.
   *
   * Note: the generated proto message is flattened (protobuf has no
   * inheritance): fields 1-6 come from `LayerTreeNode`, fields 7+ are local.
   */
  model LayerGroup is LayerTreeNode {
    @field(7) child_range: IndexRange;
    @field(8) color_tag: GroupColorTag;
  }

}
