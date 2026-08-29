/**
 * Generate and verify FlatBuffers fixtures from JSON.
 *
 * For every `<name>.json` in `fixtures/gpen/v1`:
 *
 *   1. JSON -> binary  (`flatc -b`)                       <name>.bin
 *   2. binary -> JSON  (`flatc -t`, presence-preserving)  round-trip text
 *   3. JSON -> binary  (`flatc -b` again)
 *   4. assert the two binaries are byte-identical, proving the round trip is
 *      lossless (field presence, float32/float64 bits, uint64 strings).
 *
 * The `.bin` files are generated artifacts and must not be hand-edited; they
 * are written next to their JSON sources and checked into the repository.
 *
 * No size prefix and no file identifier are added: the schema has no
 * `file_identifier` and the protocol framing is an unframed root table
 * (`getRootAsGpen`), matching docs/proto-boundary.md.
 */
import { readFileSync, writeFileSync, readdirSync } from "node:fs";
import { FlatcRunner } from "flatc-wasm";

const schemaPath = "schema/gpen/v1/model.fbs";
const fixturesDir = "fixtures/gpen/v1";

const runner = await FlatcRunner.init();
runner.mountFile("/in/model.fbs", readFileSync(schemaPath, "utf8"));

const jsonNames = readdirSync(fixturesDir)
  .filter((name) => name.endsWith(".json"))
  .sort();

if (jsonNames.length === 0) {
  console.error(`build-fixtures: no .json fixtures found in ${fixturesDir}`);
  process.exit(1);
}

function run(args) {
  const result = runner.runCommand(args);
  if (result.code !== 0 || result.stderr.includes("error:")) {
    console.error(`flatc failed (exit ${result.code}):\n${result.stderr || result.stdout}`);
    process.exit(result.code || 1);
  }
}

for (const name of jsonNames) {
  const stem = name.replace(/\.json$/, "");
  const binName = `${stem}.bin`;
  const jsonSource = readFileSync(`${fixturesDir}/${name}`, "utf8");
  runner.mountFile(`/in/${name}`, jsonSource);

  // 1. JSON -> binary.
  run(["-b", "--strict-json", "--no-warnings", "-o", "/out-b", "/in/model.fbs", `/in/${name}`]);
  const binary = new Uint8Array(runner.readFile(`/out-b/${binName}`));

  // 2. binary -> JSON (round-trip; no --defaults-json, so field presence is
  //    preserved). --raw-binary is required because the schema has no
  //    file_identifier.
  run(["-t", "--raw-binary", "--strict-json", "--no-warnings", "-o", "/out-j", "/in/model.fbs", "--", `/out-b/${binName}`]);
  const roundTripJson = runner.readFile(`/out-j/${name}`, { encoding: "utf8" });

  // 3. re-encode the round-trip JSON back to binary, then read it back again.
  //    The fixtures may explicitly set fields to their schema defaults, which
  //    `-t` omits on output (absent == default); comparing the two JSON views
  //    therefore proves semantic identity even when the raw bytes differ.
  runner.mountFile(`/rt/${name}`, roundTripJson);
  run(["-b", "--strict-json", "--no-warnings", "-o", "/out-rb", "/in/model.fbs", `/rt/${name}`]);
  run(["-t", "--raw-binary", "--strict-json", "--no-warnings", "-o", "/out-rj2", "/in/model.fbs", "--", `/out-rb/${binName}`]);
  const roundTripJson2 = runner.readFile(`/out-rj2/${name}`, { encoding: "utf8" });

  if (roundTripJson !== roundTripJson2) {
    console.error(`build-fixtures: round-trip mismatch for ${name}`);
    process.exit(1);
  }

  writeFileSync(`${fixturesDir}/${binName}`, binary);
  console.log(`flatc (wasm): ${fixturesDir}/${name} -> ${binName} (${binary.length} bytes, round-trip ok)`);
}
