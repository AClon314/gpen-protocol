/**
 * Canonical TypeSpec schema for the cross-runtime toolbar and tool settings.
 *
 * This file describes the durable/settings part of a Blender-like tool
 * system, not the DOM event state machine or Dockview layout. Pointer capture,
 * active pointer arbitration, hover/cancel state, and panel geometry remain
 * runtime concerns in the host application.
 *
 * The persistent fields mirror the useful part of Blender's `bToolRef`,
 * `Brush`, and `BrushGpencilSettings` while omitting intrusive list links,
 * RNA/IDProperty pointers, CurveMapping pointers, and runtime tool caches.
 * C source references point into `../vendor/upbge-blender/`.
 */
import "@typespec/protobuf";

using TypeSpec.Protobuf;

@package({
  name: "gpen.v1",
})
namespace gpen.v1 {
  /**
   * The five tool roles exposed by the initial floating toolbar.
   *
   * `TOOLBAR_TOOL_KIND_LASSO` is present so the disabled button has a stable protocol
   * identity even before lasso selection is implemented.
   */
  enum ToolbarToolKind {
    TOOLBAR_TOOL_KIND_INTERACTION_UNSPECIFIED: 0,
    TOOLBAR_TOOL_KIND_DRAW: 1,
    TOOLBAR_TOOL_KIND_ERASER: 2,
    TOOLBAR_TOOL_KIND_LASSO: 3,
    TOOLBAR_TOOL_KIND_LAYER_PANEL: 4,
  }

  /**
   * Persistent portion of Blender's `bToolRef` (`DNA_workspace_types.h`).
   *
   * The runtime keymap/gizmo/data-block/brush pointers are deliberately not
   * represented. `keymap_id` on `ToolbarTool` can refer to a serialized
   * `KeyMap` when a host needs to persist a shortcut binding.
   */
  model ToolReference {
    @field(1) idname: string;
    @field(2) idname_fallback: string;
    @field(3) idname_pending: string;
    @field(4) space_type: int32;
    @field(5) mode: int32;
  }

  /** Units for the brush/eraser diameter. */
  enum BrushSizeUnit {
    BRUSH_SIZE_UNIT_CSS_PIXELS_UNSPECIFIED: 0,
    BRUSH_SIZE_UNIT_BLENDER_UNITS: 1,
  }

  /**
   * Vertex paint mode of the brush (`BrushGpencilSettings.vertex_mode`,
   * `eGp_Vertex_Mode` in DNA_brush_enums.h:265).
   *
   * C starts at GPPAINT_MODE_STROKE = 0; the contract renumbers so the zero
   * value stays an explicit unspecified sentinel. Wire values must NOT be
   * mapped 1:1 to the C enum.
   */
  enum GpencilVertexMode {
    GPENCIL_VERTEX_MODE_UNSPECIFIED: 0,
    GPENCIL_VERTEX_MODE_STROKE: 1, // GPPAINT_MODE_STROKE
    GPENCIL_VERTEX_MODE_FILL: 2, // GPPAINT_MODE_FILL
    GPENCIL_VERTEX_MODE_BOTH: 3, // GPPAINT_MODE_BOTH
  }

  /**
   * Persistent subset of the grease-pencil brush flags
   * (`BrushGpencilSettings.flag` / `.flag2`, `eGPDbrush_Flag` at
   * DNA_brush_enums.h:16 and `eGPDbrush_Flag2` at line 65).
   *
   * Omitted bits are fill-tool internals, deprecated bits, runtime-only
   * stabilizer overrides, and the random-at-stroke/pressure toggles that
   * belong to the (deferred) color/random jitter settings.
   */
  model GpencilBrushFlags {
    @field(1) use_pressure: boolean; // GP_BRUSH_USE_PRESSURE (1 << 0)
    @field(2) use_strength_pressure: boolean; // GP_BRUSH_USE_STRENGTH_PRESSURE (1 << 1)
    @field(3) use_jitter_pressure: boolean; // GP_BRUSH_USE_JITTER_PRESSURE (1 << 2)
    @field(4) stabilize_mouse: boolean; // GP_BRUSH_STABILIZE_MOUSE (1 << 8)
    @field(5) group_settings: boolean; // GP_BRUSH_GROUP_SETTINGS (1 << 11)
    @field(6) group_random: boolean; // GP_BRUSH_GROUP_RANDOM (1 << 12)
    @field(7) material_pinned: boolean; // GP_BRUSH_MATERIAL_PINNED (1 << 13)
    @field(8) trim_stroke: boolean; // GP_BRUSH_TRIM_STROKE (1 << 16)
    @field(9) outline_stroke: boolean; // GP_BRUSH_OUTLINE_STROKE (1 << 17)
    @field(10) use_stroke: boolean; // GP_BRUSH_USE_STROKE (flag2, 1 << 12)
    @field(11) use_fill: boolean; // GP_BRUSH_USE_FILL (flag2, 1 << 13)
  }

  /**
   * Eraser-specific bits of `eGPDbrush_Flag`.
   *
   * Blender stores these in the same flag word as the draw flags; the
   * protocol splits them onto the eraser settings so each tool role stays
   * self-contained.
   */
  model EraserFlags {
    @field(1) occlude: boolean; // GP_BRUSH_OCCLUDE_ERASER (1 << 15)
    @field(2) keep_caps: boolean; // GP_BRUSH_ERASER_KEEP_CAPS (1 << 19)
    @field(3) active_layer_only: boolean; // GP_BRUSH_ACTIVE_LAYER_ONLY (1 << 20)
  }

  /**
   * One point in a normalized pressure response curve.
   *
   * Inputs and outputs are normalized to [0, 1]. An empty curve means the
   * identity mapping. This is a serializable replacement for Blender's
   * `CurveMapping *` pointers; hosts may validate monotonic input and endpoint
   * coverage before using it.
   */
  model PressureCurvePoint {
    @field(1) input: float32;
    @field(2) output: float32;
  }

  /** Pressure response for radius and opacity/strength. */
  model PressureMapping {
    @field(1) radius: PressureCurvePoint[];
    @field(2) opacity: PressureCurvePoint[];
  }

  /**
   * Settings used by the draw tool.
   *
   * C mapping: `Brush.size` (diameter), `Brush.color`, `Brush.alpha`,
   * `Brush.input_samples`, `Brush.spacing`, `Brush.smooth_stroke_factor`,
   * and the grease-pencil `CurveMapping` settings. `size` is a diameter, not
   * a point radius; point radii are stored separately on `Point`. `size_min`
   * and `size_max` make the UI range explicit, while `preset_id` lets a host
   * select a user-defined preset without putting a preset catalog in the
   * document schema.
   */
  model BrushSettings {
    @field(1) size: float32;
    @field(2) size_unit: BrushSizeUnit;
    @field(3) color: Color4;
    @field(4) strength: float32;
    @field(5) pressure_mapping: PressureMapping;
    @field(6) input_samples: uint32;
    @field(7) spacing: float32;
    @field(8) smooth_stroke_factor: float32;
    @field(9) size_min: float32;
    @field(10) size_max: float32;
    @field(11) preset_id: string;

    // --- Persistent `BrushGpencilSettings` fields (DNA_brush_types.h) ---
    /** Amount of smoothing to apply to newly created strokes (draw_smoothfac). */
    @field(12) draw_smooth_factor: float32;
    /** Number of times to apply the smooth factor (draw_smoothlvl). */
    @field(13) draw_smooth_levels: uint32;
    /** Number of times to subdivide new strokes (draw_subdivide). */
    @field(14) draw_subdivide: uint32;
    /** Amount of jitter applied to new strokes (draw_jitter). */
    @field(15) jitter: float32;
    /** Angle at which the brush has full thickness (draw_angle). */
    @field(16) draw_angle: float32;
    /** Factor applied when the angle changes (draw_angle_factor). */
    @field(17) draw_angle_factor: float32;
    /** Gradient control along y for color (hardness). */
    @field(18) hardness: float32;
    /** X/Y shape factor for dot gradients (aspect_ratio[2]). */
    @field(19) aspect_ratio: Vec2;
    /** Random factor for UV rotation (uv_random). */
    @field(20) uv_random: float32;
    /** Cap style for newly created strokes (caps_type). */
    @field(21) caps_type: StrokeCapType;
    /** Curve type used when converting legacy strokes (curve_type). */
    @field(22) curve_type: CurveType;
    /** Screen-space simplify threshold in pixels (simplify_px). */
    @field(23) simplify_px: float32;
    /** Vertex paint mode (vertex_mode). */
    @field(24) vertex_mode: GpencilVertexMode;
    @field(25) flags: GpencilBrushFlags;
    /** Grease-pencil draw strength (draw_strength), DNA_brush_types.h:32. */
    @field(26) draw_strength: float32; // BrushGpencilSettings::draw_strength, DNA_brush_types.h:32
  }

  /** Blender's `BrushGpencilSettings.eraser_mode`. */
  enum EraserMode {
    ERASER_MODE_SOFT_UNSPECIFIED: 0,
    ERASER_MODE_HARD: 1,
    ERASER_MODE_STROKE: 2,
  }

  /** The geometry granularity targeted by the erase command. */
  enum EraserTarget {
    ERASER_TARGET_STROKE_UNSPECIFIED: 0,
    ERASER_TARGET_POINT: 1,
  }

  /**
   * Settings for the eraser tool.
   *
   * Dissolve is intentionally not represented as an enabled operation in v1:
   * a host must reject/disable dissolve rather than silently treating it as a
   * stroke or point erase.
   */
  model EraserSettings {
    @field(1) size: float32;
    @field(2) size_unit: BrushSizeUnit;
    @field(3) strength: float32;
    @field(4) mode: EraserMode;
    @field(5) target: EraserTarget;

    /** Factor applied to strength for the soft eraser (era_strength_f). */
    @field(6) strength_factor: float32;
    /** Factor applied to thickness for the soft eraser (era_thickness_f). */
    @field(7) thickness_factor: float32;
    @field(8) flags: EraserFlags;
  }

  /** Selection operation reserved for the future lasso tool. */
  enum LassoSelectMode {
    LASSO_SELECT_MODE_SET_UNSPECIFIED: 0,
    LASSO_SELECT_MODE_ADD: 1,
    LASSO_SELECT_MODE_SUBTRACT: 2,
    LASSO_SELECT_MODE_INTERSECT: 3,
  }

  /**
   * Lasso settings are intentionally small because lasso geometry is not
   * implemented yet. The initial toolbar descriptor should set `enabled` to
   * false and expose an explicit disabled/aria-disabled state.
   */
  model LassoSettings {
    @field(1) enabled: boolean;
    @field(2) mode: LassoSelectMode;
  }

  /**
   * A toolbar entry. `active_tool_id` in `ToolbarState` is the single source
   * of truth for mutual exclusion; entries do not carry a second active bit.
   * Labels, icons, and tooltips are transportable presentation metadata, not
   * Dockview layout state.
   */
  model ToolbarTool {
    @field(1) id: string;
    @field(2) kind: ToolbarToolKind;
    @field(3) reference: ToolReference;
    @field(4) label: string;
    @field(5) tooltip: string;
    @field(6) icon: string;
    @field(7) enabled: boolean;
    @field(8) keymap_id: string;
  }

  /**
   * Per-workspace tool/session memory.
   *
   * C sources: upbge-blender/makesdna/DNA_workspace_types.h:69 (`bToolRef`)
   * and DNA_scene_types.h:1314 (`ToolSystemBrushBindings`). Asset pointers,
   * list links and runtime brush caches are represented by stable IDs only.
   */
  model ToolbarWorkspaceState {
    @field(1) workspace_name: string; // WorkSpace/WorkSpaceLayout::name, DNA_workspace_types.h:127-151
    @field(2) active_tool_ref: ToolReference; // bToolRef, DNA_workspace_types.h:69
    @field(3) last_brush_preset_id: string; // main_brush_asset_reference, DNA_scene_types.h:1328
    @field(4) eraser_size: float32; // Brush.size, DNA_brush_types.h:175
    @field(5) eraser_strength: float32; // BrushGpencilSettings::draw_strength, DNA_brush_types.h:32
    @field(6) eraser_mode: EraserMode; // BrushGpencilSettings::eraser_mode, DNA_brush_types.h:76
    @field(7) eraser_target: EraserTarget; // normalized erase operation; mode source DNA_brush_types.h:76
    /** Per-workspace tool slots, corresponding to the WorkSpace::tools bToolRef list. */
    @field(8) tool_slots: ToolbarTool[]; // bToolRef list, DNA_workspace_types.h:159
  }

  /**
   * Toolbar/session settings exchanged independently from the `Gpen`
   * document. It must not be used to persist Dockview panel geometry or live
   * pointer-capture/arbitration state.
   */
  model ToolbarState {
    @field(1) tools: ToolbarTool[];
    @field(2) active_tool_id: string;
    @field(3) brush: BrushSettings;
    @field(4) eraser: EraserSettings;
    @field(5) lasso: LassoSettings;
    @field(6) keymaps: KeyMap[];
    @field(7) workspace_states: ToolbarWorkspaceState[]; // WorkSpace::tools, DNA_workspace_types.h:159
    @field(8) active_workspace_name: string; // WorkSpaceDataRelation, DNA_workspace_types.h:224-237
    @field(9) recent_brush_preset_ids: string[]; // ToolSystemBrushBindings, DNA_scene_types.h:1328-1335
  }
}
