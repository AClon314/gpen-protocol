/**
 * Gpen v1 TypeSpec 聚合入口。
 *
 * 各领域文件共享 gpen.v1 namespace；本文件只负责导入，不重复声明模型。
 * 通用基础类型（Vec2/Vec3/Color4 等）在上一级 `../math.tsp`；
 * 非 GP 专属领域（material/workspace）也已上移 v1/，在此一并导入供 `<Gpen>` 引用。
 */
import "../math.tsp";
import "../material.tsp";
import "../workspace.tsp";
import "./stroke.tsp";
import "./drawing.tsp";
import "./layer.tsp";
import "./onion.tsp";
import "./gpen_data.tsp";
