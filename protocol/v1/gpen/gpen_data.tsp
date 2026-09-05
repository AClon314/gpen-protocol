/**
 * Grease Pencil 文档顶层模型定义。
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
   * Flags of the grease pencil data-block (`GreasePencil.flag`).
   *
   * C source: upbge-blender/makesdna/DNA_grease_pencil_types.h:157
   * (`enum GreasePencilFlag`).
   */
  model GpenFlags {
    @field(1) anim_channels_expanded: boolean; // GREASE_PENCIL_ANIM_CHANNEL_EXPANDED (1 << 0)
    @field(2) autolock_layers: boolean; // GREASE_PENCIL_AUTOLOCK_LAYERS (1 << 1)
    @field(3) stroke_order_3d: boolean; // GREASE_PENCIL_STROKE_ORDER_3D (1 << 2)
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
   * `LayerGroup.child_range` + `child_indices`.
   *
   * C-only fields omitted: `id`, `adt`, `layers_data_legacy`,
   * `attribute_storage`, `vertex_group_names`, `runtime`.
   */
  model Gpen {
    @field(1) drawings: DrawingSlot[];
    @field(2) nodes: LayerTreeNode[];
    @field(3) layers: Layer[];
    @field(4) groups: LayerGroup[];
    @field(5) materials: MaterialSlot[];

    /** Uses 0xffffffff to mean "no active node", matching the current Zig sentinel (C: NULL `active_node` pointer). */
    @field(6) active_node_index: uint32;

    @field(7) onion_skinning_settings: OnionSkinningSettings;
    @field(8) flags: GpenFlags;

    /**
     * Immediate child node indices, concatenated in each group's C list
     * order. A group's `child_range` indexes this vector.
     */
    @field(9) child_indices: uint32[];

    /** Toolbar/session preferences are persisted with the document/workspace. */
    @field(10) toolbar_state?: ToolbarState; // WorkSpace::tools / bToolRef, DNA_workspace_types.h:159
    /** Rebuildable workspace and panel state; runtime UI caches are excluded. */
    @field(11) workspace_ui?: WorkspaceUi; // WorkSpace/WorkSpaceLayout, DNA_workspace_types.h:127-151
  }

}
