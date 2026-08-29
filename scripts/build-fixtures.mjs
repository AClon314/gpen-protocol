/**
 * Generate and verify FlatBuffers fixtures from programmatic sample documents.
 *
 * Each entry in SAMPLES is the source of truth for one fixture. The script
 * writes a readable JSON debug view and the corresponding FlatBuffers binary,
 * then verifies JSON -> bin -> JSON -> bin round-tripping and byte
 * reproducibility. Adding a fixture only requires adding another entry here.
 *
 * No size prefix and no file identifier are added: the schema has no
 * `file_identifier` and the protocol framing is an unframed root table
 * (`getRootAsGpen`), matching docs/proto-boundary.md.
 */
import { mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { FlatcRunner } from "flatc-wasm";

const schemaPath = "schema/gpen/v1/model.fbs";
const fixturesDir = "fixtures/gpen/v1";
const NONE_INDEX = 0xffffffff;

const SAMPLES = {
  minimal: () => ({
    active_node_index: NONE_INDEX,
  }),

  full: () => ({
    drawings: [
      {
        drawing: {
          type: 0,
          strokes: [
            {
              points: [
                {
                  x: 10,
                  y: 20,
                  z: 0,
                  radius: 2,
                  opacity: 1,
                  pressure: 0.75,
                  time: 0,
                  rotation: 0,
                  vertex_color: { r: 1, g: 0.5, b: 0.25, a: 1 },
                  flags: { selected: false, locked: false, filled: false },
                  tilt: { x: 2, y: -3 },
                  twist: 45,
                  pointer_type: 2,
                  timestamp: 1234.5,
                  miter_angle: 0,
                  handle_type_left: 0,
                  handle_type_right: 0,
                  nurbs_weight: 1,
                },
              ],
              curve_type: 0,
              material_index: 0,
              start_cap: 0,
              end_cap: 1,
              softness: 0,
              fill_color: { r: 0, g: 0, b: 0, a: 0 },
              fill_id: 0,
              flags: { cyclic: false, selected: false, hidden: false, fill_visible: true },
              id: "stroke-1",
              init_time: 0,
              fill_opacity: 0,
              aspect_ratio: 1,
              u_scale: 1,
              uv_rotation: 0,
              uv_translation: { x: 0, y: 0 },
              uv_scale: { x: 1, y: 1 },
              u_translation: 0,
              anchor: {
                coordinate_space: 2,
                document_id: "doc-1",
                frame_path: "top",
                transform: { elements: [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1] },
                scroll_offset: { x: 0, y: 0 },
                device_pixel_ratio: 2,
                page_zoom: 1,
              },
              resolution: 0,
              nurbs_order: 0,
              nurbs_knot_mode: 0,
              custom_knots: [],
            },
          ],
        },
      },
    ],
    nodes: [
      {
        name: "Root",
        type: 1,
        item_index: 0,
        parent_index: NONE_INDEX,
        color: { x: 0, y: 0, z: 0 },
      },
      {
        name: "Ink",
        type: 0,
        item_index: 0,
        parent_index: 0,
        color: { x: 0.1, y: 0.2, z: 0.3 },
      },
    ],
    layers: [
      {
        name: "Ink",
        type: 0,
        item_index: 0,
        parent_index: 0,
        color: { x: 0.1, y: 0.2, z: 0.3 },
        frames: [{ frame_number: 1, drawing_index: 0, type: 0, is_end: false }],
        masks: [],
        blend_mode: 0,
        opacity: 1,
        view_layer_name: "",
        active_mask_index: NONE_INDEX,
        pass_index: 0,
        radius_offset: 0,
      },
    ],
    groups: [
      {
        name: "Root",
        type: 1,
        item_index: 0,
        parent_index: NONE_INDEX,
        color: { x: 0, y: 0, z: 0 },
        child_range: { start: 0, len: 1 },
        color_tag: 0,
      },
    ],
    materials: [
      {
        name: "Ink",
        stroke_color: { r: 0, g: 0, b: 0, a: 1 },
        fill_color: { r: 0, g: 0, b: 0, a: 0 },
        mode: 0,
      },
    ],
    active_node_index: 1,
    child_indices: [1],
  }),

  "full.ui": () => ({
    drawings: [],
    nodes: [],
    layers: [],
    groups: [],
    materials: [],
    active_node_index: NONE_INDEX,
    child_indices: [],
    toolbar_state: {
      tools: [
        {
          id: "draw",
          kind: 1,
          reference: { idname: "builtin.draw", idname_fallback: "", idname_pending: "", space_type: 1, mode: 0 },
          label: "Draw",
          tooltip: "Draw",
          icon: "draw",
          enabled: true,
          keymap_id: "gpen.draw",
        },
        {
          id: "eraser",
          kind: 2,
          reference: { idname: "builtin.eraser", idname_fallback: "", idname_pending: "", space_type: 1, mode: 0 },
          label: "Eraser",
          tooltip: "Erase",
          icon: "eraser",
          enabled: true,
          keymap_id: "gpen.eraser",
        },
        {
          id: "lasso",
          kind: 3,
          reference: { idname: "builtin.lasso", idname_fallback: "", idname_pending: "", space_type: 1, mode: 0 },
          label: "Lasso",
          tooltip: "Lasso",
          icon: "lasso",
          enabled: false,
          keymap_id: "gpen.lasso",
        },
        {
          id: "layers",
          kind: 4,
          reference: { idname: "builtin.layers", idname_fallback: "", idname_pending: "", space_type: 1, mode: 0 },
          label: "Layers",
          tooltip: "Layers",
          icon: "layers",
          enabled: true,
          keymap_id: "gpen.layers",
        },
        {
          id: "interaction",
          kind: 0,
          reference: { idname: "builtin.interaction", idname_fallback: "", idname_pending: "", space_type: 1, mode: 0 },
          label: "Interaction",
          tooltip: "Interaction",
          icon: "pointer",
          enabled: true,
          keymap_id: "gpen.interaction",
        },
      ],
      active_tool_id: "draw",
      brush: {
        size: 12,
        size_unit: 0,
        color: { r: 0.1, g: 0.2, b: 0.3, a: 1 },
        strength: 1,
        pressure_mapping: { radius: [], opacity: [] },
        input_samples: 4,
        spacing: 0.1,
        smooth_stroke_factor: 0,
        size_min: 1,
        size_max: 100,
        preset_id: "brush.ink",
        draw_smooth_factor: 0,
        draw_smooth_levels: 0,
        draw_subdivide: 0,
        jitter: 0,
        draw_angle: 0,
        draw_angle_factor: 0,
        hardness: 0,
        aspect_ratio: { x: 1, y: 1 },
        uv_random: 0,
        caps_type: 0,
        curve_type: 0,
        simplify_px: 0,
        vertex_mode: 1,
        flags: { use_pressure: true, use_strength_pressure: true },
      },
      eraser: {
        size: 24,
        size_unit: 0,
        strength: 1,
        mode: 0,
        target: 0,
        strength_factor: 1,
        thickness_factor: 1,
        flags: { occlude: false, keep_caps: true, active_layer_only: false },
      },
      lasso: { enabled: false, mode: 0 },
      keymaps: [],
      workspace_states: [
        {
          workspace_name: "Drawing",
          active_tool_ref: { idname: "builtin.draw", idname_fallback: "", idname_pending: "", space_type: 1, mode: 0 },
          last_brush_preset_id: "brush.ink",
          eraser_size: 24,
          eraser_strength: 1,
          eraser_mode: 0,
          eraser_target: 0,
        },
      ],
      active_workspace_name: "Drawing",
      recent_brush_preset_ids: ["brush.ink", "brush.pencil"],
    },
    workspace_ui: {
      name: "Drawing",
      active_space_type: 1,
      active_tool_ref: { idname: "builtin.draw", idname_fallback: "", idname_pending: "", space_type: 1, mode: 0 },
      panels: [
        {
          id: "layers",
          space_type: 1,
          region_id: 4,
          tool_ref: { idname: "builtin.layers", idname_fallback: "", idname_pending: "", space_type: 1, mode: 0 },
          collapsible: true,
          expanded: true,
        },
      ],
      layout: "{\"version\":1,\"root\":[]}",
      layout_version: 1,
      active_frame: 1,
      viewport_zoom: 1,
      viewport_pan: { x: 0, y: 0 },
    },
  }),

  owned: () => ({
    drawings: [
      {
        drawing: {
          type: 0,
          strokes: [
            {
              points: [
                { x: 0, y: 0, z: 0, radius: 1, opacity: 1, pressure: 0.5 },
                { x: 5, y: 3, z: 0, radius: 1, opacity: 1, pressure: 0.8 },
              ],
              curve_type: 0,
              material_index: 0,
              start_cap: 0,
              end_cap: 0,
              softness: 0.25,
              id: "stroke-owned-1",
            },
          ],
        },
      },
    ],
    active_node_index: NONE_INDEX,
  }),

  reference: () => ({
    drawings: [
      {
        reference: {
          type: 1,
          id_reference: "9007199254740993",
        },
      },
    ],
    active_node_index: NONE_INDEX,
  }),

  "invalid-drawing-slot-both": () => ({
    drawings: [
      {
        drawing: { type: 0, strokes: [] },
        reference: { type: 1, id_reference: "123" },
      },
    ],
    active_node_index: NONE_INDEX,
  }),

  "invalid-drawing-slot-empty": () => ({
    drawings: [{}],
    active_node_index: NONE_INDEX,
  }),

  "invalid-parent-index": () => ({
    nodes: [
      {
        name: "Root",
        type: 1,
        item_index: 0,
        parent_index: NONE_INDEX,
      },
      {
        name: "Child",
        type: 0,
        item_index: 0,
        parent_index: 7,
      },
    ],
    layers: [
      {
        name: "Child",
        type: 0,
        item_index: 0,
        parent_index: 7,
      },
    ],
    groups: [
      {
        name: "Root",
        type: 1,
        item_index: 0,
        parent_index: NONE_INDEX,
        child_range: { start: 0, len: 1 },
      },
    ],
    child_indices: [1],
    active_node_index: 0,
  }),
};

const runner = await FlatcRunner.init();
runner.mountFile("/in/model.fbs", readFileSync(schemaPath, "utf8"));
mkdirSync(fixturesDir, { recursive: true });

function run(args) {
  const result = runner.runCommand(args);
  if (result.code !== 0 || result.stderr.includes("error:")) {
    console.error(`flatc failed (exit ${result.code}):\n${result.stderr || result.stdout}`);
    process.exit(result.code || 1);
  }
}

function equalBytes(left, right) {
  return left.length === right.length && left.every((value, index) => value === right[index]);
}

for (const [stem, createSample] of Object.entries(SAMPLES)) {
  const name = `${stem}.json`;
  const binName = `${stem}.bin`;
  const jsonSource = `${JSON.stringify(createSample(), null, 2)}\n`;
  writeFileSync(`${fixturesDir}/${name}`, jsonSource);
  runner.mountFile(`/in/${name}`, jsonSource);

  // 1. JSON -> binary.
  run(["-b", "--strict-json", "--no-warnings", "-o", "/out-b", "/in/model.fbs", `/in/${name}`]);
  const binary = new Uint8Array(runner.readFile(`/out-b/${binName}`));

  // 2. binary -> JSON (round-trip; no --defaults-json, so field presence is
  //    preserved). --raw-binary is required because the schema has no
  //    file_identifier.
  run(["-t", "--raw-binary", "--strict-json", "--no-warnings", "-o", "/out-j", "/in/model.fbs", "--", `/out-b/${binName}`]);
  const roundTripJson = runner.readFile(`/out-j/${name}`, { encoding: "utf8" });

  // 3. Re-encode the round-trip JSON and compare both its JSON view and its
  //    bytes. Explicit schema defaults may be omitted by flatc's JSON output,
  //    so the first JSON view is the semantic comparison point as well.
  runner.mountFile(`/rt/${name}`, roundTripJson);
  run(["-b", "--strict-json", "--no-warnings", "-o", "/out-rb", "/in/model.fbs", `/rt/${name}`]);
  const reencodedBinary = new Uint8Array(runner.readFile(`/out-rb/${binName}`));
  run(["-t", "--raw-binary", "--strict-json", "--no-warnings", "-o", "/out-rj2", "/in/model.fbs", "--", `/out-rb/${binName}`]);
  const roundTripJson2 = runner.readFile(`/out-rj2/${name}`, { encoding: "utf8" });

  if (roundTripJson !== roundTripJson2) {
    console.error(`build-fixtures: round-trip mismatch for ${name}`);
    process.exit(1);
  }
  if (!equalBytes(binary, reencodedBinary)) {
    console.error(`build-fixtures: non-reproducible binary for ${name}`);
    process.exit(1);
  }

  writeFileSync(`${fixturesDir}/${binName}`, binary);
  console.log(`flatc (wasm): ${fixturesDir}/${name} -> ${binName} (${binary.length} bytes, round-trip ok, bytes stable)`);
}
