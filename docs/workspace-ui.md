# Workspace/UI 协议设计（v1）

状态：协议层设计，2026-08-29。

`protocol/v1/*.tsp` 是唯一事实来源；`.proto`、FlatBuffers schema 和 accessor 都由
生成链产生。本文件只说明持久化边界，不定义 Dockview、Blender UI 或客户端的运行时
状态机。

## 三层语义

`Gpen` 现在直接承载三层可以保存/恢复的状态：

1. **文档层**：`Gpen` 原有的 drawings、nodes、layers、groups、materials、flags 等
   数据。它描述笔迹和图层内容，是文档本身的事实来源。
2. **工具栏/会话层**：`Gpen.toolbar_state`（field **10**，类型
   `ToolbarState`）。`ToolbarState` 仍可作为独立消息使用，适合只保存工具栏或会话
   偏好；嵌入 `Gpen` 后则可随文档/工作区快照一起传输。它包含工具条、当前工具、画笔、
   橡皮、keymap，以及追加的 `workspace_states`、最近 brush preset ID 和 active
   workspace。`ToolbarWorkspaceState.tool_slots` 对应一个 workspace 的 `bToolRef`
   槽位集合，`last_brush_preset_id` 和 eraser 字段保存切换工具时的记忆。
3. **workspace/UI 层**：`Gpen.workspace_ui`（field **11**，类型 `WorkspaceUi`）。
   它描述可重建的 workspace 名称、当前 editor 的 `Space_ID`/`eSpace_Type`、当前
   `ToolReference`、面板条目和 host 布局快照。workspace/UI 层不改变文档图层的语义，
   也不把 Dockview 的布局树变成 gpen 的业务模型。

两个 Gpen 字段都是 optional，保持旧文档和只有文档层的传输兼容；新增字段只追加，既有
field number 不重排。

## Blender 对应关系

| 协议结构 | Blender DNA 对应 | 协议化处理 |
| --- | --- | --- |
| `WorkspaceUi.name` | `WorkSpaceLayout::name`，`WorkSpace` / `WorkSpaceLayout` in `DNA_workspace_types.h` | 保存稳定布局名称 |
| `active_space_type` | `ScrArea::spacetype` / `Space_ID` (`DNA_space_enums.h`) | 保留 C editor 数值，并在注释中列出映射；不新增 host-specific enum |
| `active_tool_ref`、`PanelUi.tool_ref` | `bToolRef`、`WorkSpace::tools` (`DNA_workspace_types.h`) | 只保留可恢复的 idname/space/mode 等字段 |
| `PanelUi` | `bScreen`、`ScrArea`、`ARegion`、`Panel` (`DNA_screen_types.h`) | 用稳定 `id`、space/region 数值、tool ref 和 `expanded` 重建面板 |
| `layout` | `WorkSpaceLayout` 指向的 `bScreen`，host 侧 Dockview snapshot | **不透明**字符串；版本号和内部 JSON 由 host 自己定义、迁移和解释 |
| `viewport_zoom` / `viewport_pan` | `RegionView3D::dist` / `camzoom`、`RegionView3D::ofs[3]` (`DNA_view3d_types.h`) | 可重建的 view3d 导航状态（当前协议用 `Vec2` 保存 host 投影）；不保存生成的矩阵 |
| workspace window context | `wmWindow` (`DNA_windowmanager_types.h`) | 只作为重建边界的来源，不序列化 window handle、pointer 或 GHOST 状态 |
| user preference boundary | `UserDef` (`DNA_userdef_types.h`) | 不把全局用户配置或 IDProperty blob 偷渡进 workspace snapshot |

`PanelUi` 的核心 v1 字段为：`id: string`、`space_type: int32`、`region_id: int32`、
`tool_ref: ToolReference`、`expanded: boolean`；另有 `collapsible` 能力位，便于 host
重建与当前面板一致的收起入口。面板的 intrusive list links、PanelType、layout pointer、
几何尺寸和 runtime data 都不入协议。

`active_space_type` 的常用 Blender 数值映射为：`0 EMPTY`、`1 VIEW3D`、`2 GRAPH`、
`3 OUTLINER`、`4 PROPERTIES`、`5 FILE`、`6 IMAGE`、`7 INFO`、`8 SEQ`、`9 TEXT`、
`12 ACTION`、`13 NLA`、`16 NODE`、`18 CONSOLE`、`19 USERPREF`、`20 CLIP`、`21 TOPBAR`、
`22 STATUSBAR`、`23 SPREADSHEET`、`24 PROJECT`。这些数值来自
`../vendor/upbge-blender/makesdna/DNA_space_enums.h`；未知值仍由 host 按服务端完整
数据处理，不在协议层添加业务校验。

## 工具/画笔偏好边界

`ToolReference` 对应 `bToolRef` 的持久字段；`ToolbarWorkspaceState.tool_slots` 保存
每个 workspace 的工具槽，避免把一个全局 `ToolbarState.tools` 误当成所有 workspace 的
工具配置。`BrushSettings` 保存 `Brush` 和 `BrushGpencilSettings` 中用于重建工具设置的
字段，包括尺寸/颜色/强度、采样/间距、压力曲线、GP 平滑/细分/抖动/角度、caps、curve
类型、vertex mode、flags 和 draw strength。`recent_brush_preset_ids` 与
`last_brush_preset_id` 是稳定 preset/asset ID，不是 Blender 的 asset 或 brush 指针。

`BrushGpencilSettings` 中依赖 `CurveMapping *`、材质指针、RNA/IDProperty 和运行时缓存的
内容不序列化；v1 使用 `PressureMapping` 的点数组替代压力曲线指针。橡皮记忆保留
size/strength/mode/target 以及可重建的强度和厚度因子；pointer capture、hover、active
pointer arbitration、临时绘制状态仍属于 host runtime。

## 明确排除项

协议只接受可重建持久字段。以下内容不入 `WorkspaceUi`、`ToolbarState` 或其子消息：

- C intrusive list 的 `next`/`prev`、所有 pointer、window handle、allocator 和 ABI
  padding/layout；
- `IDProperty`、RNA pointer、operator/poll/callback pointer；
- `PanelType`、UI layout pointer、绘制几何缓存、生成的 view/projection matrix；
- `wmWindow` 的 GHOST/runtime 状态、Blender runtime cache、dirty/redraw/event state；
- Dockview 内部拖拽、pointer capture、焦点、动画和临时 preview；
- 未版本化的业务规则。`layout` 只是 host 专属的版本化不透明快照，协议不解释其内部
  JSON，也不强制客户端补做领域校验。

这保持了三层的恢复顺序：先恢复文档，再根据 `ToolbarState` 恢复工具/画笔上下文，最后
用 `WorkspaceUi.layout`、panel 条目和 view3d 导航状态重建 host UI。
