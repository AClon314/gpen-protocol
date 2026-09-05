/**
 * 工作区、屏幕、区域和面板布局定义。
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
   * Blender editor/space type (`eSpace_Type` / `Space_ID`).
   *
   * C source: upbge-blender/makesdna/DNA_space_enums.h:1145-1185.
   * 数值顺序必须与 Blender 保持一致，包含已经 deprecated 的历史空位；
   * 不要压缩、重排或复用这些数值，未来的未知值由 wire 层保留。
   */
  enum SpaceType {
    SPACE_TYPE_EMPTY_UNSPECIFIED: 0,
    SPACE_TYPE_VIEW3D: 1,
    SPACE_TYPE_GRAPH: 2,
    SPACE_TYPE_OUTLINER: 3,
    SPACE_TYPE_PROPERTIES: 4,
    SPACE_TYPE_FILE: 5,
    SPACE_TYPE_IMAGE: 6,
    SPACE_TYPE_INFO: 7,
    SPACE_TYPE_SEQ: 8,
    SPACE_TYPE_TEXT: 9,
    SPACE_TYPE_IMASEL: 10, // deprecated: SPACE_IMASEL
    SPACE_TYPE_SOUND: 11, // deprecated: SPACE_SOUND
    SPACE_TYPE_ACTION: 12,
    SPACE_TYPE_NLA: 13,
    SPACE_TYPE_SCRIPT: 14, // deprecated/TODO: SPACE_SCRIPT
    SPACE_TYPE_TIME: 15, // deprecated: SPACE_TIME
    SPACE_TYPE_NODE: 16,
    SPACE_TYPE_LOGIC: 17, // legacy: SPACE_LOGIC
    SPACE_TYPE_CONSOLE: 18,
    SPACE_TYPE_USERPREF: 19,
    SPACE_TYPE_CLIP: 20,
    SPACE_TYPE_TOPBAR: 21,
    SPACE_TYPE_STATUSBAR: 22,
    SPACE_TYPE_SPREADSHEET: 23,
    SPACE_TYPE_PROJECT: 24,
  }

  /**
   * Blender region type (`eRegion_Type`).
   *
   * C source: upbge-blender/makesdna/DNA_screen_types.h:680-704.
   * 数值对应当前 `RGN_TYPE_NUM == 17` 的固定顺序。
   */
  enum RegionType {
    REGION_TYPE_WINDOW_UNSPECIFIED: 0,
    REGION_TYPE_HEADER: 1,
    REGION_TYPE_CHANNELS: 2,
    REGION_TYPE_TEMPORARY: 3,
    REGION_TYPE_UI: 4,
    REGION_TYPE_TOOLS: 5,
    REGION_TYPE_TOOL_PROPS: 6,
    REGION_TYPE_PREVIEW: 7,
    REGION_TYPE_HUD: 8,
    REGION_TYPE_NAV_BAR: 9,
    REGION_TYPE_EXECUTE: 10,
    REGION_TYPE_FOOTER: 11,
    REGION_TYPE_TOOL_HEADER: 12,
    REGION_TYPE_XR: 13,
    REGION_TYPE_ASSET_SHELF: 14,
    REGION_TYPE_ASSET_SHELF_HEADER: 15,
    REGION_TYPE_SCRUBBING: 16,
  }

  /**
   * Low-bit base alignment of a Blender region (`RGN_ALIGN_*`).
   *
   * C source: upbge-blender/makesdna/DNA_screen_types.h:716-745.
   * `RegionLayout.alignment_flags` separately stores the high-bit split/stack
   * flags, so this enum does not discard those values.
   */
  enum RegionAlignment {
    REGION_ALIGNMENT_NONE_UNSPECIFIED: 0,
    REGION_ALIGNMENT_TOP: 1,
    REGION_ALIGNMENT_BOTTOM: 2,
    REGION_ALIGNMENT_LEFT: 3,
    REGION_ALIGNMENT_RIGHT: 4,
    REGION_ALIGNMENT_HSPLIT: 5,
    REGION_ALIGNMENT_VSPLIT: 6,
    REGION_ALIGNMENT_FLOAT: 7,
    REGION_ALIGNMENT_QSPLIT: 8,
  }

  /**
   * A structured, Blender-like workspace layout.
   *
   * C source: upbge-blender/makesdna/DNA_workspace_types.h:127-135
   * (`WorkSpaceLayout`). `id` is a stable protocol ID, not a C pointer;
   * `screen` inlines the referenced screen for this single-layout payload.
   * `schema_version` is the gpen structured-layout version and is unrelated
   * to the opaque `WorkspaceUi.layout_version` host snapshot version.
   */
  model WorkspaceLayout {
    @field(1) id: string;
    @field(2) name: string;
    @field(3) screen: ScreenLayout;
    @field(4) schema_version: uint32;
  }

  /**
   * The serializable screen area map (`bScreen` plus its layout lists).
   *
   * C source: upbge-blender/makesdna/DNA_screen_types.h:95-185.
   * The arrays replace the C `ListBase` lists and preserve their order.
   * Screen-level `regionbase` entries are runtime regions and are deliberately
   * excluded from this model.
   */
  model ScreenLayout {
    @field(1) id: string;
    @field(2) name: string;
    @field(3) vertices: ScreenVertex[];
    @field(4) edges: ScreenEdge[];
    @field(5) areas: ScreenArea[];
  }

  /**
   * A shared screen-grid vertex.
   *
   * C source: upbge-blender/makesdna/DNA_screen_types.h:161-165
   * (`ScrVert.vec`). `position` is expressed as integer screen pixels even
   * though the shared `Vec2` wire representation uses float32.
   */
  model ScreenVertex {
    @field(1) id: uint32;
    @field(2) position: Vec2;
  }

  /**
   * An edge in the screen area map.
   *
   * C source: upbge-blender/makesdna/DNA_screen_types.h:168-174
   * (`ScrEdge`). `v1_id` and `v2_id` reference `ScreenLayout.vertices`;
   * intrusive `next`/`prev` links, flags, and padding are not persisted.
   */
  model ScreenEdge {
    @field(1) id: uint32;
    @field(2) v1_id: uint32;
    @field(3) v2_id: uint32;
    @field(4) border: boolean;
  }

  /**
   * A region belonging to an active or inactive area space.
   *
   * C source: upbge-blender/makesdna/DNA_screen_types.h:809-863
   * (`ARegion`). `id` is stable only within its containing area/space. The
   * rectangle is a geometry hint; hosts may recompute it from area geometry,
   * alignment, size, and the current window.
   *
   * `winrct`, `winx`, and `winy` are derived/cache values in Blender and are
   * represented here only by the explicit rectangle hint and user size. The
   * ARegion runtime descriptor/data, callbacks, draw buffers, and other
   * runtime state are excluded.
   */
  model RegionLayout {
    @field(1) id: uint32;
    @field(2) region_type: RegionType;
    @field(3) alignment: RegionAlignment;
    @field(4) alignment_flags: uint32;
    @field(5) hidden: boolean;
    @field(6) size: Vec2;
    @field(7) rect_min: Vec2;
    @field(8) rect_max: Vec2;
  }

  /**
   * An inactive editor space retained by a screen area.
   *
   * C source: upbge-blender/makesdna/DNA_space_types.h:95-101
   * (`SpaceLink`). Only its stable space type and region list are kept;
   * `SpaceType` descriptors, callbacks, `ListBase` links, and runtime data
   * are rebuilt by the host.
   */
  model AreaSpace {
    @field(1) space_type: SpaceType;
    @field(2) regions: RegionLayout[];
  }

  /**
   * A rectangular editor area and its active space.
   *
   * C source: upbge-blender/makesdna/DNA_screen_types.h:610-673
   * (`ScrArea`). The four vertex IDs are ordered bottom-left, top-left,
   * top-right, bottom-right and shared IDs express adjacent areas. The active
   * space is represented by `space_type` + `regions`; older inactive spaces
   * are retained in `inactive_spaces`.
   *
   * `totrct`, `winx`, and `winy` are derived geometry/cache fields and are not
   * duplicated. `ListBase` pointers, `SpaceType` runtime descriptors, area
   * handlers/action zones, and other runtime fields are also excluded.
   */
  model ScreenArea {
    @field(1) id: uint32;
    @field(2) v1_id: uint32;
    @field(3) v2_id: uint32;
    @field(4) v3_id: uint32;
    @field(5) v4_id: uint32;
    @field(6) space_type: SpaceType;
    @field(7) space_subtype: int32;
    @field(8) regions: RegionLayout[];
    @field(9) inactive_spaces: AreaSpace[];
  }

  /**
   * A persisted workspace panel entry.
   *
   * C sources: upbge-blender/makesdna/DNA_screen_types.h:250 (`Panel`),
   * DNA_screen_types.h:825 (`ARegion.regiontype`), and
   * DNA_workspace_types.h:69 (`bToolRef`). Intrusive list links, PanelType,
   * layout pointers, runtime data, and geometry caches are intentionally
   * omitted; `id` is the stable host identifier used to rebuild the panel.
   */
  model PanelUi {
    @field(1) id: string; // Panel::panelname, DNA_screen_types.h:259
    @field(2) space_type: int32; // ScrArea::spacetype, DNA_screen_types.h:632
    @field(3) region_id: int32; // ARegion::regiontype, DNA_screen_types.h:825
    @field(4) tool_ref: ToolReference; // bToolRef, DNA_workspace_types.h:69
    @field(5) collapsible: boolean; // Panel UI capability, DNA_screen_types.h:250
    @field(6) expanded: boolean; // Panel::flag / PNL_CLOSED, DNA_screen_types.h:220
  }

  /**
   * Rebuildable workspace/UI state stored as part of Gpen.
   *
   * C sources: upbge-blender/makesdna/DNA_workspace_types.h:151 (`WorkSpace`),
   * DNA_windowmanager_types.h:166 (`wmWindow`), DNA_screen_types.h:95
   * (`bScreen`), DNA_screen_types.h:610 (`ScrArea`), and
   * DNA_view3d_types.h:458 (`RegionView3D`). Lists, pointers, PanelType,
   * IDProperty, window handles, generated matrices, and runtime caches are not
   * serialized. `layout` is an opaque, versioned host snapshot (for example a
   * Dockview layout JSON); the protocol does not interpret its DOM structure.
   */
  model WorkspaceUi {
    @field(1) name: string; // WorkSpaceLayout::name, DNA_workspace_types.h:133
    /** Space_ID value; 0 EMPTY, 1 VIEW3D, 2 GRAPH, 3 OUTLINER, 4 PROPERTIES,
     * 5 FILE, 6 IMAGE, 7 INFO, 8 SEQ, 9 TEXT, 12 ACTION, 13 NLA, 16 NODE,
     * 18 CONSOLE, 19 USERPREF, 20 CLIP, 21 TOPBAR, 22 STATUSBAR, 23
     * SPREADSHEET, 24 PROJECT; values follow DNA_space_enums.h:1152. */
    @field(2) active_space_type: int32;
    @field(3) active_tool_ref: ToolReference; // bToolRef, DNA_workspace_types.h:69
    @field(4) panels: PanelUi[]; // bScreen/ARegion/Panel, DNA_screen_types.h:95-250
    @field(5) layout: string; // WorkSpaceLayout/bScreen snapshot, DNA_workspace_types.h:127, DNA_screen_types.h:95
    @field(6) layout_version: uint32; // host snapshot version, WorkSpaceLayout/bScreen: DNA_workspace_types.h:127, DNA_screen_types.h:95
    @field(7) active_frame: int32; // active timeline context, wmWindow/Scene context: DNA_windowmanager_types.h:166
    @field(8) viewport_zoom: float32; // RegionView3D::dist/camzoom, DNA_view3d_types.h:515-523
    @field(9) viewport_pan: Vec2; // 2D host projection of RegionView3D::ofs[3], DNA_view3d_types.h:521
    /** Structured Blender-like screen/area/region layout; the opaque snapshot above remains unchanged. */
    @field(10) structured_layout?: WorkspaceLayout;
  }

}
