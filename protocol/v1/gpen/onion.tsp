/**
 * 洋葱皮设置定义。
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
   * Onion skinning mode.
   *
   * C source: upbge-blender/makesdna/DNA_grease_pencil_types.h:167
   * (`enum GreasePencilOnionSkinningMode : int8_t`).
   */
  enum OnionSkinningMode {
    ONION_SKINNING_MODE_ABSOLUTE_UNSPECIFIED: 0,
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
    @field(1) use_custom_colors: boolean; // GP_ONION_SKINNING_USE_CUSTOM_COLORS (1 << 0)
    @field(2) use_fade: boolean; // GP_ONION_SKINNING_USE_FADE (1 << 1)
    @field(3) show_loop: boolean; // GP_ONION_SKINNING_SHOW_LOOP (1 << 2)
  }

  /**
   * Onion skinning filter per keyframe type.
   *
   * C source: upbge-blender/makesdna/DNA_grease_pencil_types.h:188
   * (`enum GreasePencilOnionSkinningFilter : uint8_t`).
   * Note: the order matches `eBezTriple_KeyframeType` (DNA_curve_enums.h:229).
   */
  model OnionSkinningFilter {
    @field(1) keyframe: boolean; // GP_ONION_SKINNING_FILTER_KEYTYPE_KEYFRAME (1 << 0)
    @field(2) extreme: boolean; // GP_ONION_SKINNING_FILTER_KEYTYPE_EXTREME (1 << 1)
    @field(3) breakdown: boolean; // GP_ONION_SKINNING_FILTER_KEYTYPE_BREAKDOWN (1 << 2)
    @field(4) jitter: boolean; // GP_ONION_SKINNING_FILTER_KEYTYPE_JITTER (1 << 3)
    @field(5) move_hold: boolean; // GP_ONION_SKINNING_FILTER_KEYTYPE_MOVEHOLD (1 << 4)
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
    @field(1) opacity: float32;
    @field(2) mode: OnionSkinningMode;
    @field(3) flags: OnionSkinningFlags;
    @field(4) filter: OnionSkinningFilter;
    @field(5) num_frames_before: int32;
    @field(6) num_frames_after: int32;
    @field(7) color_before: Color4;
    @field(8) color_after: Color4;
  }

}
