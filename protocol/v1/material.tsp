/**
 * Grease Pencil 材质槽和材质标志定义。
 *
 * 本文件是 gpen v1 TypeSpec 源文件的一部分；protobuf 由 TypeSpec 生成。
 */
import "@typespec/protobuf";

using TypeSpec.Protobuf;

@package({
  name: "gpen.v1",
})
namespace gpen.v1 {
  /** Material drawing mode (`MaterialGPencilStyle.mode`). */
  enum MaterialStrokeMode {
    MATERIAL_STROKE_MODE_LINE_UNSPECIFIED: 0,
    MATERIAL_STROKE_MODE_DOT: 1,
    MATERIAL_STROKE_MODE_SQUARE: 2,
  }

  /** Durable flags from `MaterialGPencilStyle.flag`. */
  model MaterialFlags {
    @field(1) hidden: boolean; // GP_MATERIAL_HIDE
    @field(2) locked: boolean; // GP_MATERIAL_LOCKED
    @field(3) hide_onion_skin: boolean; // GP_MATERIAL_HIDE_ONIONSKIN
    @field(4) stroke_holdout: boolean; // GP_MATERIAL_IS_STROKE_HOLDOUT
    @field(5) fill_holdout: boolean; // GP_MATERIAL_IS_FILL_HOLDOUT
  }

  /**
   * One material slot of the grease pencil data-block.
   *
   * C source: upbge-blender/makesdna/DNA_grease_pencil_types.h:441 —
   * `GreasePencil.material_array` (array of `struct Material *` with
   * `material_array_num` entries), and
   * `makesdna/DNA_material_types.h:298` (`MaterialGPencilStyle`). The
   * Material pointer itself is represented by this stable slot plus its
   * durable drawing properties; runtime GPU/material pointers are omitted.
   */
  model MaterialSlot {
    @field(1) name: string;
    @field(2) stroke_color: Color4;
    @field(3) fill_color: Color4;
    @field(4) mode: MaterialStrokeMode;
    @field(5) flags: MaterialFlags;
  }

}
