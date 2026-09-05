/**
 * 笔画、采样点及笔画锚点定义。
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
   * Stroke point flags.
   *
   * C source: upbge-blender/makesdna/DNA_gpencil_legacy_types.h:24
   * (`enum eGPDspoint_Flag`). C only defines GP_SPOINT_SELECT (1 << 0) and
   * GP_SPOINT_TAG (1 << 1); `locked` and `filled` are normalized editor state
   * without a direct C bit.
   */
  model PointFlags {
    @field(1) selected: boolean;
    @field(2) locked: boolean;
    @field(3) filled: boolean;
  }

  /**
   * Input device type recorded with a point sample.
   *
   * Blender exposes tablet state through `wmTabletData`; browser hosts also
   * need the DOM `PointerEvent.pointerType` value. The enum is normalized so
   * the protocol does not depend on Blender event-number constants.
   */
  enum PointerType {
    POINTER_TYPE_UNKNOWN_UNSPECIFIED: 0,
    POINTER_TYPE_MOUSE: 1,
    POINTER_TYPE_PEN: 2,
    POINTER_TYPE_TOUCH: 3,
    POINTER_TYPE_ERASER: 4,
  }

  /**
   * A stroke point.
   *
   * C source: upbge-blender/makesdna/DNA_gpencil_legacy_types.h:308
   * (`struct bGPDspoint`), normalized against the modern grease-pencil
   * CurvesGeometry attributes (radius, opacity, vertex_color, tilt). `tilt`
   * uses DOM-compatible degrees for its x/y axes and `twist` uses degrees
   * clockwise from the pen's reference direction. Blender adapters convert
   * `wmTabletData.tilt` to these units. Bezier handle positions/types and
   * NURBS weights are included so the advertised `CurveType` values do not
   * lose their control geometry. `time` remains Blender's relative
   * seconds-from-stroke-start value. `timestamp` is a source timestamp in
   * milliseconds (DOM `PointerEvent.timeStamp` compatible); zero means that
   * the source did not provide one.
   */
  model Point {
    @field(1) x: float32;
    @field(2) y: float32;
    @field(3) z: float32;
    @field(4) radius: float32;
    @field(5) opacity: float32;
    @field(6) pressure: float32;
    @field(7) time: float32;
    @field(8) rotation: float32;
    @field(9) vertex_color: Color4;
    @field(10) flags: PointFlags;
    @field(11) tilt: Vec2;
    @field(12) twist: float32;
    @field(13) pointer_type: PointerType;
    @field(14) timestamp: float64;
    @field(15) miter_angle: float32;
    @field(16) handle_left: Vec3;
    @field(17) handle_right: Vec3;
    @field(18) handle_type_left: BezierHandleType;
    @field(19) handle_type_right: BezierHandleType;
    @field(20) nurbs_weight: float32;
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
    STROKE_CAP_TYPE_ROUND_UNSPECIFIED: 0,
    STROKE_CAP_TYPE_FLAT: 1,
  }

  /**
   * Stroke flags.
   *
   * C source: upbge-blender/makesdna/DNA_gpencil_legacy_types.h:71
   * (`enum eGPDstroke_Flag`). `cyclic` maps to GP_STROKE_CYCLIC (1 << 7) and
   * `selected` to GP_STROKE_SELECT (1 << 3). `hidden` maps to the modern
   * `hide_stroke` curve attribute; `fill_visible` is the normalized inverse
   * of legacy `GP_STROKE_NOFILL` and has no single modern bit.
   */
  model StrokeFlags {
    @field(1) cyclic: boolean;
    @field(2) selected: boolean;
    @field(3) hidden: boolean;
    @field(4) fill_visible: boolean;
  }

  /**
   * A stroke: the simplified version of the curve drawn by the user in one
   * mouse-down -> mouse-up operation.
   *
   * C source: upbge-blender/makesdna/DNA_gpencil_legacy_types.h:458
   * (`struct bGPDstroke`), normalized against the modern grease-pencil
   * CurvesGeometry curve attributes. `id` is a stable host-generated ID for
   * incremental rendering, undo/redo, and storage; it is not Blender's
   * render-only stroke index.
   *
   * C field mapping: material_index = mat_nr, start_cap/end_cap = caps[2],
   * fill_color = vert_color_fill[4], fill_id = "fill_id" curve attribute,
   * init_time = inittime. `softness` is the normalized inverse of legacy
   * `bGPDstroke.hardness` (the GP3 conversion writes 1 - hardness, see
   * grease_pencil_convert_legacy.cc:884). The UV/aspect fields and explicit
   * Bezier/NURBS controls retain durable legacy and modern curve attributes
   * without serializing Blender caches.
   */
  model Stroke {
    @field(1) points: Point[];
    @field(2) curve_type: CurveType;
    @field(3) material_index: uint32;
    @field(4) start_cap: StrokeCapType;
    @field(5) end_cap: StrokeCapType;
    @field(6) softness: float32;
    @field(7) fill_color: Color4;
    @field(8) fill_id: uint32;
    @field(9) flags: StrokeFlags;
    @field(10) id: string;
    @field(11) init_time: float64;
    @field(12) fill_opacity: float32;
    @field(13) aspect_ratio: float32;
    @field(14) u_scale: float32;
    @field(15) uv_rotation: float32;
    @field(16) uv_translation: Vec2;
    @field(17) uv_scale: Vec2;
    @field(18) u_translation: float32;
    @field(19) anchor?: StrokeAnchor;
    @field(20) resolution: uint32;
    @field(21) nurbs_order: uint32;
    @field(22) nurbs_knot_mode: NurbsKnotMode;
    @field(23) custom_knots: float32[];
  }

  /**
   * Host context needed to keep a stroke attached to a web document.
   *
   * `transform` maps the stroke point space into the target frame's document
   * CSS-pixel space. It is authoritative and can encode canvas transforms,
   * iframe offsets, page zoom, and device-pixel-ratio conversions. The other
   * values record the sampling context for diagnostics and viewport-to-
   * document conversion; renderers must not substitute current DPR/zoom for
   * the saved transform.
   */
  model StrokeAnchor {
    @field(1) coordinate_space: CoordinateSpace;
    @field(2) document_id: string;
    @field(3) frame_path: string;
    @field(4) transform: Matrix4x4F32;
    @field(5) scroll_offset: Vec2;
    @field(6) device_pixel_ratio: float32;
    @field(7) page_zoom: float32;
  }

}
