# TypeSpec 覆盖审计：toolbar / layer / stroke / point / drawing / frame

> 审计时间：2026-08-28（deepseek-v4-flash sub-agent，见 gpen-js `docs/交接.md` 第六节）
> 审计对象：`protocol/v1/{gpen,curve,keyMap,tool}.tsp`（协议唯一事实来源）
> 对照源码：`../vendor/upbge-blender`（= upbge/source/blender）
> - makesdna/DNA_grease_pencil_types.h、DNA_gpencil_legacy_types.h、
>   DNA_brush_types.h、DNA_brush_enums.h、DNA_workspace_types.h、
>   DNA_windowmanager_types.h、DNA_material_types.h、DNA_curves_types.h
> - blenkernel/BKE_grease_pencil.hh、blenkernel/intern/grease_pencil.cc、
>   grease_pencil_convert_legacy.cc、grease_pencil_attributes.cc

## 结论

五个系统（toolbar/画笔、layer、stroke/point、drawing/frame、keymap）经逐字段核对，
**原有覆盖已基本完整**；本轮共补齐三类缺口：

1. **画笔设置（BrushGpencilSettings 持久化子集）**：原 `BrushSettings` 只含 Brush
   通用字段（size/color/alpha/spacing/smooth_stroke_factor 等），缺 GPencil 专属的
   平滑/细分/抖动/角度/硬度/UV 随机/caps/顶点模式/flag 位。
2. **Layer 域属性（GP3 layer-domain attributes）**：`pass_index`、`tint_color`、
   `radius_offset` 三个持久化 layer attribute 未入协议。
3. **KeyframeType 完整性**：`BEZT_KEYTYPE_GENERATED`（C 值 5）此前被显式排除。

未新增但记录在矩阵中的项（fill 工具全套、random/jitter 颜色、vertex groups、texture
矩阵缓存等）均为“建议后续”或“运行时不需要”，不阻塞 v1 五个系统。

### 新增字段清单（全部追加，既有 field number 未动）

`protocol/v1/tool.tsp`：

- `enum GpencilVertexMode`：`UNSPECIFIED=0 / STROKE=1 / FILL=2 / BOTH=3`
  （C `eGp_Vertex_Mode` 从 0 起，重新编号，wire 值≠C 值）
- `model GpencilBrushFlags`（eGPDbrush_Flag/Flag2 持久化子集）：
  use_pressure(1)、use_strength_pressure(2)、use_jitter_pressure(3)、
  stabilize_mouse(4)、group_settings(5)、group_random(6)、material_pinned(7)、
  trim_stroke(8)、outline_stroke(9)、use_stroke(10)、use_fill(11)
- `model EraserFlags`（eGPDbrush_Flag 的擦除专属位）：
  occlude(1)、keep_caps(2)、active_layer_only(3)
- `BrushSettings` 追加 12–25：draw_smooth_factor(12)、draw_smooth_levels(13)、
  draw_subdivide(14)、jitter(15)、draw_angle(16)、draw_angle_factor(17)、
  hardness(18)、aspect_ratio: Vec2(19)、uv_random(20)、caps_type(21)、
  curve_type(22)、simplify_px(23)、vertex_mode(24)、flags(25)
- `EraserSettings` 追加 6–8：strength_factor(6)、thickness_factor(7)、flags(8)

`protocol/v1/gpen.tsp`：

- `Layer` 追加 16–18：pass_index: uint32(16)、tint_color: Color4(17)、
  radius_offset: float32(18)
- `Stroke` 文档补充：`softness` = 1 − legacy `hardness`（convert_legacy.cc:884）

`protocol/v1/curve.tsp`：

- `KeyframeType` 追加 `KEYFRAME_TYPE_GENERATED: 5`（BEZT_KEYTYPE_GENERATED），
  六个 C 值全覆盖

`protocol/v1/keyMap.tsp`：无字段变更；`ToolbarTool.keymap_id` ↔ `KeyMap.idname`
关联规则写入 `docs/proto-boundary.md`（跨消息不变量）。

---

## 差异矩阵

图例：✅ 已覆盖（tsp 字段）｜⏭ 运行时/派生，不入协议｜➕ 本轮已新增｜🧭 建议后续（未新增）

### 1. Toolbar / 画笔（DNA_workspace_types.h `bToolRef`；DNA_brush_types.h `Brush` + `BrushGpencilSettings`；DNA_brush_enums.h）

| Blender 字段 | 处置 | 说明 |
|---|---|---|
| `bToolRef.idname / idname_fallback / idname_pending / space_type / mode` | ✅ `ToolReference` 1–5 | 完全覆盖 |
| `bToolRef.tag` | ⏭ | 仅避免重复初始化，运行时语义 |
| `bToolRef.properties`（IDProperty） | ⏭ | 边界：IDProperty 不入协议（keyMap.tsp 头部同述） |
| `bToolRef_Runtime.*`（cursor/keymap/gizmo_group/data_block/brush_type/op/index/flag） | ⏭ | 全部为运行时工具注册信息 |
| `Brush.size / color[3] / alpha / spacing / input_samples / smooth_stroke_factor / jitter / rate` | ✅ `BrushSettings` 1–11（rate 未收，见下） | size=直径；color 走 `Color4` |
| `Brush.rate`（airbrush 速率） | 🧭 | 非 v1 工具栏需求，后续如需加 `rate` |
| `Brush.unprojected_size`（Blender 单位直径） | ✅ `BrushSettings.size_unit` | BRUSH_SIZE_UNIT_BLENDER_UNITS 即对应语义 |
| `Brush.gpencil_brush_type`（eBrushGPaintType） | ✅ `ToolbarToolKind` | 由工具角色表达，无需复制 enum |
| `BrushGpencilSettings.draw_smoothfac` | ➕ `draw_smooth_factor`(12) | |
| `BrushGpencilSettings.draw_smoothlvl` | ➕ `draw_smooth_levels`(13) | |
| `BrushGpencilSettings.draw_subdivide` | ➕ `draw_subdivide`(14) | |
| `BrushGpencilSettings.draw_jitter` | ➕ `jitter`(15) | |
| `BrushGpencilSettings.draw_angle / draw_angle_factor` | ➕ `draw_angle`(16) / `draw_angle_factor`(17) | |
| `BrushGpencilSettings.hardness` | ➕ `hardness`(18) | 与 Stroke.softness 同源（1−hardness） |
| `BrushGpencilSettings.aspect_ratio[2]` | ➕ `aspect_ratio: Vec2`(19) | GP3 curve 属性只存 x/y 比值，adapter 转换 |
| `BrushGpencilSettings.uv_random` | ➕ `uv_random`(20) | |
| `BrushGpencilSettings.caps_type` | ➕ `caps_type: StrokeCapType`(21) | 复用 gpen.tsp enum |
| `BrushGpencilSettings.curve_type`（legacy 转换用） | ➕ `curve_type: CurveType`(22) | |
| `BrushGpencilSettings.simplify_px` | ➕ `simplify_px`(23) | 屏幕空间简化阈值 |
| `BrushGpencilSettings.vertex_mode`（eGp_Vertex_Mode） | ➕ `vertex_mode: GpencilVertexMode`(24) | 重新编号 |
| `eGPDbrush_Flag / Flag2` 持久化位 | ➕ `GpencilBrushFlags` + `EraserFlags` | 见清单；fill 工具位、STABILIZE_MOUSE_TEMP、deprecated 位排除 |
| `BrushGpencilSettings.eraser_mode / era_strength_f / era_thickness_f` | ✅➕ `EraserSettings` 1–5（mode/target）+ 6–8（strength_factor/thickness_factor/flags） | dissolve 仍按 v1 红线拒绝 |
| `BrushGpencilSettings.fill_*`（fill_factor/threshold/simplylvl/solver/direction/layer_mode/draw_mode/extend_mode/gap_factor/dilate_pixels…） | 🧭 | fill 工具不在 v1 工具栏；全量排除，后续开 fill 时补 |
| `BrushGpencilSettings.random_hue/saturation/value` + color_jitter_flag | 🧭 | 随机颜色抖动 UI 后续再做 |
| `draw_random_press / draw_random_strength` + flag2 随机位（USE_*_AT_STROKE / *_RAND_PRESS） | 🧭 | 依赖 CurveMapping 随机曲线，后续随 random 面板 |
| `active_smooth / simplify_f / outline_fac / conversion_threshold / fill_extend_fac` | 🧭 | 低优先级的“平滑/简化/描边转换”微调 |
| `BrushGpencilSettings.curve_*`（9 个 CurveMapping 指针） | ✅ 替代 | `PressureMapping`（radius/opacity 曲线点数组）已覆盖 |
| `material / material_alt` 指针 | ⏭ | 引用经 `MaterialSlot.name` 表达；`GP_BRUSH_MATERIAL_PINNED` 位已收 |

### 2. Layer（DNA_grease_pencil_types.h `GreasePencilLayer` / `LayerTreeGroup` / `TreeNode`；BKE_grease_pencil.hh `Layer`）

| Blender 字段 | 处置 | 说明 |
|---|---|---|
| `TreeNode.name / type / color[3] / flag`（10 位全） | ✅ `LayerTreeNode` 1–6 | 10 个 tree-node flag 位全部映射进 `LayerFlags` 1–10 |
| `TreeNode.parent / children`（intrusive） | ✅ 替代 | `parent_index` + `child_range`/`child_indices`（adjacency 向量） |
| `Layer.frames_storage` | ✅ 替代 | `frames: Frame[]`（Map key 物化为 frame_number） |
| `Layer.blend_mode / opacity` | ✅ `Layer` 9–10 | |
| `Layer.masks / active_mask_index` | ✅ `Layer` 8、15 | `LayerMask` = layer_name + hidden/inverted |
| `Layer.parent / parsubstr / parentinv` | ✅ `Layer` 11、13（`LayerParent`、`Matrix4x4F32`） | 指针→object_name/bone_name |
| `Layer.translation[3] / rotation[3] / scale[3]` | ✅ `Layer` 12（`Transform`） | 仅 UI 记录，计算走 wrapper |
| `Layer.viewlayername` | ✅ `Layer` 14（view_layer_name） | “viewlayer_render”过滤语义即此 |
| Layer 域属性 `"pass_index"` | ➕ `Layer` 16（pass_index） | grease_pencil_convert_legacy.cc:1104；渲染 pass 过滤 |
| Layer 域属性 `"tint_color"` | ➕ `Layer` 17（tint_color） | grease_pencil.cc:2511；a==0 表示无 tint |
| Layer 域属性 `"radius_offset"` | ➕ `Layer` 18（radius_offset） | grease_pencil.cc:2495；0 表示无偏移 |
| `GreasePencilLayerTreeNodeFlag.DISABLE_MASKS_IN_VIEWLAYER` | ✅ `LayerFlags.disable_masks_in_viewlayer`(9) | |
| `GroupColorTag` | ✅ `GroupColorTag` 0–8 | 重新编号（C 从 −1 起） |
| `LayerRuntime / LayerGroupRuntime`（frames 缓存、nodes_cache…） | ⏭ | 纯运行时缓存（BKE_grease_pencil.hh `LayerRuntime`/`LayerGroupRuntime`） |
| legacy `bGPDlayer`（tintcolor/gstep/gcolor/partype/vertex_paint_opacity/layer_mat…） | ⏭ | GP2 专属；GP3 无对应物，tint 已由 modifiers/属性表达 |

### 3. Stroke / Point（DNA_gpencil_legacy_types.h `bGPDstroke`/`bGPDspoint` + 现代 CurvesGeometry 属性）

| Blender 字段 | 处置 | 说明 |
|---|---|---|
| 点属性：position / radius / opacity / vertex_color / delta_time / rotation / `.selection` | ✅ `Point` 1–10 | radius=Blender 单位；time=delta_time；rotation=uv_rot；selection→flags.selected |
| 点属性：handle_positions_left/right、handle_type_left/right、nurbs_weight | ✅ `Point` 16–20 | |
| 点 legacy：`uv_fac / uv_fill[2]`、`strength` | ⏭ | GP3 以 texture 矩阵（运行时缓存）替代；strength→opacity 归一化 |
| 点 legacy：`GP_SPOINT_TAG` | ⏭ | 编辑操作临时标记 |
| tilt / twist / pointer_type / timestamp / miter_angle | ✅ `Point` 11–15 | DOM 兼容角度单位 |
| 曲线属性：cyclic / init_time / start_cap / end_cap / softness / aspect_ratio / material_index / fill_color / fill_id / hide_stroke | ✅ `Stroke` 2–9、11–13、6 等 | softness=1−hardness（已文档化）；hide_stroke→flags.hidden |
| 曲线属性：curve_type / nurbs_order / knots_mode / custom_knots | ✅ `Stroke` 2、20–23 | |
| 曲线 legacy：`thickness` | ✅ 替代 | 已归一化为逐点 radius（LEGACY_RADIUS_CONVERSION_FACTOR） |
| 曲线 legacy：`hardness` | ✅ 替代 | softness 逆映射 |
| 曲线 legacy：`uv_rotation / uv_translation / uv_scale / aspect_ratio` | ✅ `Stroke` 13–18 | |
| 曲线 legacy：`select_index` | ⏭ | 运行时选择索引 |
| 曲线 legacy：`GP_STROKE_HELP / NOFILL / 3DSPACE / 2DSPACE / 2DIMAGE` | ⏭ | HELP 为 GP2 注解专用；NOFILL→fill_visible；2D/3D 由 Point.xyz+anchor 表达 |
| 曲线 legacy：`dvert`（顶点组权重） | 🧭 | 需 vertex_group_names 体系，后续（Gpen.vertex_group_names 一并） |
| 曲线 legacy：`editcurve`（bGPDcurve） | 🧭 | GP2 贝塞尔编辑曲线，后续如需再收（Bezier 控制已在 Point 上） |
| texture 矩阵 / fills / triangles / normals 缓存 | ⏭ | 全部为 `DrawingRuntime` 派生缓存（BKE_grease_pencil.hh `FillCache`/`TriangleCache`/texture_matrices/curve_plane_normals） |

### 4. Drawing / Frame（DNA_grease_pencil_types.h + BKE_grease_pencil.hh `Layer::frames()`）

| Blender 字段 | 处置 | 说明 |
|---|---|---|
| `GreasePencilDrawingBase.type / flag` | ✅ `DrawingBase.type`（flag 为 TODO 空位，省略） | |
| `GreasePencilDrawing.geometry`（CurvesGeometry） | ✅ 替代 | 归一化为 `Drawing.strokes: Stroke[]`（boundary 明示） |
| `GreasePencilDrawingReference.id_reference` | ✅ `DrawingReference.id_reference: uint64` | 稳定宿主 ID，非指针 |
| `DrawingSlot` 互斥 | ✅ 约定 | 两个 optional 字段 + 校验不变量 |
| `GreasePencilFrame.drawing_index / flag / type` | ✅ `Frame` 1–4 | is_end 归一化 drawing_index==−1 |
| `GreasePencilFrame::end()` | ✅ `Frame.is_end`(5) | |
| `GreasePencilFrameFlag` 两 bit | ✅ `FrameFlags` 1–2 | |
| `eBezTriple_KeyframeType` 六值 | ✅➕ `KeyframeType` 0–5 | 本轮补 GENERATED=5 |
| `GreasePencilOnionSkinningSettings` | ✅ `OnionSkinningSettings` 1–8 | mode/flag/filter 全覆盖 |
| `GreasePencil.attributes_active_index / vertex_group_active_index` | ⏭ | 通用属性 UI 索引，协议不序列化属性存储 |
| `GreasePencil.flag` 三 bit | ✅ `GpenFlags` 1–3 | |
| drawing user_count / runtime | ⏭ | 运行时引用计数 |

### 5. KeyMap（DNA_windowmanager_types.h `wmKeyMap` / `wmKeyMapItem` / `wmKeyMapDiffItem`）

| Blender 字段 | 处置 | 说明 |
|---|---|---|
| `wmKeyMapItem`：idname/propvalue_str/propvalue/type/val/direction/shift/ctrl/alt/oskey/hyper/keymodifier/flag/maptype/id | ✅ `KeyMapItem` 1–11 | KM_ANY=−1 归一化为正枚举值；`id` 正负语义保留 |
| `wmKeyMapItem.properties`（IDProperty） | ⏭ | 边界：IDProperty 不入协议 |
| `wmKeyMapItem.ptr` | ⏭ | 运行时 RNA 指针 |
| `wmKeyMapDiffItem` | ✅ `KeyMapDiffItem` 1–2（inline） | |
| `wmKeyMap`：items/diff_items/idname/spaceid/regionid/owner_id/flag/kmi_id | ✅ `KeyMap` 1–8 | |
| `wmKeyMap.poll / poll_modal_item / modal_items` | ⏭ | 回调/运行时 |
| `ToolbarTool.keymap_id` ↔ `KeyMap` 关联 | ✅ 文档 | 新不变量：非空 keymap_id 须匹配同 ToolbarState 内 `KeyMap.idname`（或宿主注册的内建 keymap），见 proto-boundary.md |

---

## 后续建议（未在本轮实现）

1. **vertex groups**：`Gpen.vertex_group_names` + 曲线/点权重（`dvert`），需同时设计
   `Gpen.vertex_group_active_index`（C-only 字段，现被边界排除）。
2. **fill 工具**：`BrushGpencilSettings.fill_*` 全套 + `LassoSettings` 解禁，随 fill
   工具实现一起进协议。
3. **random/颜色抖动**：`draw_random_press/strength`、`random_hue/saturation/value`、
   `color_jitter_flag`、flag2 随机位。
4. **airbrush `rate`**、`active_smooth`、`simplify_f`、`outline_fac`、
   `conversion_threshold` 等微调项按需追加。
5. **GP2 专属**：`bGPDcurve`（editcurve）、注解 gstep/gcolor、palette 体系 —
   GP3 无对应物，不建议入协议。
