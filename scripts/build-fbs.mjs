/**
 * Generate the FlatBuffers schema (model.fbs) from the canonical protobuf
 * schema (protocol/gpen/v1.proto) using the official flatc compiler compiled
 * to WebAssembly (flatc-wasm, zero native dependencies).
 *
 * Run via: npm run build:fbs
 *
 * Notes:
 * - `--keep-proto-id` pins flatbuffers field ids to (proto field number - 1),
 *   keeping the two schemas traceable.
 * - flatc's proto translation does not emit `root_type` (the `--root-type`
 *   flag only overrides an existing one), so it is appended here.
 * - Type references are emitted fully qualified (`gpen.v1.Color4`); they are
 *   simplified to plain names inside the `gpen.v1` namespace to match the
 *   hand-written style.
 */
import { readFileSync, writeFileSync } from "node:fs";
import { FlatcRunner } from "flatc-wasm";

const protoPath = "protocol/gpen/v1.proto";
const outPath = "schema/gpen/v1/model.fbs";

const runner = await FlatcRunner.init();
runner.mountFile("/in/gpen/v1.proto", readFileSync(protoPath, "utf8"));

const { code, stdout, stderr } = runner.runCommand([
  "--proto",
  "--keep-proto-id",
  "--no-warnings",
  "-o",
  "/out",
  "/in/gpen/v1.proto",
]);

if (code !== 0) {
  console.error(stderr || stdout);
  process.exit(code);
}

const generated = runner.readFile("/out/v1.fbs", { encoding: "utf8" });
const cleaned =
  generated
    .replace(/gpen\.v1\.(\w+)/g, "$1") // simplify fully-qualified refs
    .trimEnd() +
  "\n\n" +
  "root_type Gpen;\n";

writeFileSync(outPath, cleaned);
console.log(`flatc (wasm): ${protoPath} -> ${outPath}`);
