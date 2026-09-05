/**
 * 绘画数据、绘画引用和时间帧定义。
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
   * Type of drawing data (`GreasePencilDrawingBase.type`).
   *
   * C source: upbge-blender/makesdna/DNA_grease_pencil_types.h:64
   * (`enum GreasePencilDrawingType : int8_t`).
   */
  enum DrawingType {
    DRAWING_TYPE_GP_DRAWING_UNSPECIFIED: 0,
    DRAWING_TYPE_GP_DRAWING_REFERENCE: 1,
  }

  /**
   * Base class for drawings and drawing references, mirroring
   * `struct GreasePencilDrawingBase`.
   *
   * C source: upbge-blender/makesdna/DNA_grease_pencil_types.h:205.
   *
   * The C `flag` member (`GreasePencilDrawingBaseFlag`, line 72) is reserved
   * but defines no bits yet (TODO in C) and is therefore omitted. The `type`
   * discriminator is redundant with the `DrawingSlot` payload fields; C
   * defaults it to GP_DRAWING.
   */
  model DrawingBase {
    @field(1) type: DrawingType;
  }

  /**
   * A grease pencil drawing is a set of strokes.
   *
   * C source: upbge-blender/makesdna/DNA_grease_pencil_types.h:221
   * (`struct GreasePencilDrawing`, embeds a `GreasePencilDrawingBase`). C
   * stores the stroke data as `CurvesGeometry` plus custom attributes; this
   * contract normalizes it to explicit `Stroke`/`Point` messages (see
   * docs/proto-boundary.md).
   *
   * `model is DrawingBase` composes the base fields (type = 1) into the
   * generated proto message, mirroring the C base-struct embedding.
   */
  model Drawing is DrawingBase {
    @field(2) strokes: Stroke[];
  }

  /**
   * A reference to another GreasePencil data-block.
   *
   * C source: upbge-blender/makesdna/DNA_grease_pencil_types.h:237
   * (`struct GreasePencilDrawingReference`, embeds a
   * `GreasePencilDrawingBase`). If the referenced data-block has multiple
   * drawings, this reference covers all of them sequentially (see the note
   * on `GreasePencilLayer->frames()` in C).
   *
   * `id_reference` is a stable host/data-block ID assigned by the adapter. It
   * is not the C `GreasePencil *` pointer value.
   */
  model DrawingReference is DrawingBase {
    @field(2) id_reference: uint64;
  }

  /**
   * One entry of the drawings array: either an owned drawing or a reference
   * to a drawing in another data-block.
   *
   * C source: upbge-blender/makesdna/DNA_grease_pencil_types.h:205 — C stores
   * `GreasePencil->drawing_array` as an array of `GreasePencilDrawingBase *`.
   *
   * The old proto expressed the payload as a `oneof payload`. The TypeSpec
   * protobuf emitter cannot emit union-typed properties yet (see
   * microsoft/typespec issue 1854), so the oneof is modeled as two optional
   * message fields. This is wire-compatible with the old oneof (same field
   * numbers and types); mutual exclusion is no longer enforced by the
   * schema, only by convention.
   */
  model DrawingSlot {
    @field(1) drawing?: Drawing;
    @field(2) reference?: DrawingReference;
  }

  /**
   * Frame flags.
   *
   * C source: upbge-blender/makesdna/DNA_grease_pencil_types.h:81
   * (`enum GreasePencilFrameFlag`).
   */
  model FrameFlags {
    @field(1) selected: boolean; // GP_FRAME_SELECTED (1 << 0)
    @field(2) implicit_hold: boolean; // GP_FRAME_IMPLICIT_HOLD (1 << 1)
  }

  /**
   * A single keyframe in the timeline; references a drawing by index into
   * the drawings array.
   *
   * C source: upbge-blender/makesdna/DNA_grease_pencil_types.h:255
   * (`struct GreasePencilFrame`).
   *
   * Note: C stores frames in a `Map<int, GreasePencilFrame>` keyed by frame
   * number; the map key is materialized as `frame_number` here. When set,
   * the frame is implicitly held until the next frame (fixed duration, see
   * `implicit_hold`).
   */
  model Frame {
    @field(1) frame_number: int32;
    @field(2) drawing_index: uint32;
    @field(3) type: KeyframeType;
    @field(4) flags: FrameFlags;

    /** True for Blender's `GreasePencilFrame::end()` / drawing index -1. */
    @field(5) is_end: boolean;
  }

}
