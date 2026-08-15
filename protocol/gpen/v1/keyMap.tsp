/**
 * Canonical TypeSpec schema for persisted and cross-runtime keymap
 * definitions.
 *
 * This is the TypeSpec counterpart of `protocol/gpen/v1/keyMap.proto`. It
 * follows Blender's wmKeyMap / wmKeyMapItem semantics but intentionally omits
 * list pointers, callback pointers, and other runtime-only fields. Opaque
 * IDProperty payloads are also left out for now until the project defines a
 * dedicated serialization contract for them.
 *
 * C source references point into the checked-in Blender sources under
 * `../vendor/upbge-blender/`. The C structs here (wmKeyMapItem,
 * wmKeyMapDiffItem, wmKeyMap) are flat: no base-class composition exists in
 * C, so no inheritance is needed beyond the proto message layout.
 */
namespace gpen.v1;

/**
 * Flags of a keymap item (`wmKeyMapItem.flag`).
 *
 * C source: upbge-blender/makesdna/DNA_windowmanager_types.h:291
 * (`enum eKMI_Flag : uint8_t`).
 */
model KeyMapItemFlags {
  inactive: boolean; // KMI_INACTIVE (1 << 0)
  expanded: boolean; // KMI_EXPANDED (1 << 1)
  user_modified: boolean; // KMI_USER_MODIFIED (1 << 2)
  update: boolean; // KMI_UPDATE (1 << 3)
  repeat_ignore: boolean; // KMI_REPEAT_IGNORE (1 << 4)
}

/**
 * How the keymap item input is mapped (`wmKeyMapItem.maptype`).
 *
 * C source: upbge-blender/makesdna/DNA_windowmanager_types.h:314
 * (`enum eKMI_MapType : uint8_t`).
 *
 * Value 2 was deprecated in Blender and used to be tweak.
 */
enum KeyMapItemMapType {
  KEY_MAP_ITEM_MAP_TYPE_KEYBOARD: 0, // KMI_TYPE_KEYBOARD
  KEY_MAP_ITEM_MAP_TYPE_MOUSE: 1, // KMI_TYPE_MOUSE
  KEY_MAP_ITEM_MAP_TYPE_TEXTINPUT: 3, // KMI_TYPE_TEXTINPUT
  KEY_MAP_ITEM_MAP_TYPE_TIMER: 4, // KMI_TYPE_TIMER
  KEY_MAP_ITEM_MAP_TYPE_NDOF: 5, // KMI_TYPE_NDOF
}

/**
 * Event value to match (`wmKeyMapItem.val`).
 *
 * C source: upbge-blender/windowmanager/WM_types.hh:317.
 *
 * Blender also uses KM_ANY = -1 for matching any event value. This contract
 * normalizes that sentinel to a dedicated positive enum member.
 */
enum KeyMapEventValue {
  KEY_MAP_EVENT_VALUE_NOTHING: 0, // KM_NOTHING
  KEY_MAP_EVENT_VALUE_PRESS: 1, // KM_PRESS
  KEY_MAP_EVENT_VALUE_RELEASE: 2, // KM_RELEASE
  KEY_MAP_EVENT_VALUE_CLICK: 3, // KM_CLICK
  KEY_MAP_EVENT_VALUE_DOUBLE_CLICK: 4, // KM_DBL_CLICK
  KEY_MAP_EVENT_VALUE_PRESS_DRAG: 5, // KM_PRESS_DRAG
  KEY_MAP_EVENT_VALUE_ANY: 6, // KM_ANY = -1 in C
}

/**
 * The 2D direction of the event, used when
 * `event_value == KEY_MAP_EVENT_VALUE_PRESS_DRAG`.
 *
 * C source: upbge-blender/windowmanager/WM_types.hh:341.
 *
 * Blender uses KM_ANY = -1 to mean "ignore drag direction". This contract
 * normalizes that sentinel to KEY_MAP_EVENT_DIRECTION_ANY.
 */
enum KeyMapEventDirection {
  KEY_MAP_EVENT_DIRECTION_UNSPECIFIED: 0,
  KEY_MAP_EVENT_DIRECTION_N: 1, // KM_DIRECTION_N
  KEY_MAP_EVENT_DIRECTION_NE: 2, // KM_DIRECTION_NE
  KEY_MAP_EVENT_DIRECTION_E: 3, // KM_DIRECTION_E
  KEY_MAP_EVENT_DIRECTION_SE: 4, // KM_DIRECTION_SE
  KEY_MAP_EVENT_DIRECTION_S: 5, // KM_DIRECTION_S
  KEY_MAP_EVENT_DIRECTION_SW: 6, // KM_DIRECTION_SW
  KEY_MAP_EVENT_DIRECTION_W: 7, // KM_DIRECTION_W
  KEY_MAP_EVENT_DIRECTION_NW: 8, // KM_DIRECTION_NW
  KEY_MAP_EVENT_DIRECTION_ANY: 9, // KM_ANY = -1 in C
}

/**
 * Modifier match state for one modifier slot of `wmKeyMapItem`.
 *
 * C source: upbge-blender/windowmanager/WM_types.hh:332.
 *
 * Blender stores KM_ANY = -1, KM_NOTHING = 0, KM_MOD_HELD = 1 for each
 * modifier slot. This contract keeps the same semantics with explicit
 * positive values.
 */
enum KeyMapModifierMatch {
  KEY_MAP_MODIFIER_MATCH_NOTHING: 0, // KM_NOTHING
  KEY_MAP_MODIFIER_MATCH_HELD: 1, // KM_MOD_HELD
  KEY_MAP_MODIFIER_MATCH_ANY: 2, // KM_ANY = -1 in C
}

/**
 * Modifier keys of a keymap item.
 *
 * C source: upbge-blender/makesdna/DNA_windowmanager_types.h:373 —
 * `wmKeyMapItem.shift` / `ctrl` / `alt` / `oskey` / `hyper`, five int8_t
 * slots stored inline in the C struct; grouped into a message here.
 */
model KeyMapModifiers {
  shift: KeyMapModifierMatch;
  ctrl: KeyMapModifierMatch;
  alt: KeyMapModifierMatch;

  /** Also known as Apple / Windows key / Super. */
  oskey: KeyMapModifierMatch;

  hyper: KeyMapModifierMatch;
}

/**
 * Partial copy of the event, for matching by event handler.
 *
 * C source: upbge-blender/makesdna/DNA_windowmanager_types.h:344
 * (`struct wmKeyMapItem`).
 *
 * C-only members omitted: list pointers (next/prev), `properties`
 * (opaque IDProperty), runtime `ptr` (RNA pointer).
 *
 * C field mapping: operator_idname = idname, modal_property_value_name =
 * propvalue_str, modal_property_value = propvalue, event_type = type,
 * event_value = val, event_direction = direction,
 * key_modifier_event_type = keymodifier, map_type = maptype.
 */
model KeyMapItem {
  /** Operator idname. Modal keymaps may instead use modal_property_value. */
  operator_idname: string;

  /** Blender stores this as propvalue_str for temporary modal loading support. */
  modal_property_value_name: string;

  /** Used when the item belongs to a modal map. */
  modal_property_value: int32;

  /** wmEventType code such as LEFTMOUSE, EVT_GKEY, etc. */
  event_type: int32;

  event_value: KeyMapEventValue;

  /** Only meaningful when event_value == KEY_MAP_EVENT_VALUE_PRESS_DRAG. */
  event_direction: KeyMapEventDirection;

  modifiers: KeyMapModifiers;

  /** Raw-key modifier event type. */
  key_modifier_event_type: int32;

  flags: KeyMapItemFlags;
  map_type: KeyMapItemMapType;

  /** Positive when overriding builtins, negative otherwise. */
  id: int32;
}

/**
 * Used instead of wmKeyMapItem for diff keymaps.
 *
 * C source: upbge-blender/makesdna/DNA_windowmanager_types.h:408
 * (`struct wmKeyMapDiffItem`). C keeps pointers to the wmKeyMapItem entries;
 * this contract inlines the items.
 */
model KeyMapDiffItem {
  remove_item: KeyMapItem;
  add_item: KeyMapItem;
}

/**
 * Flags of a keymap (`wmKeyMap.flag`).
 *
 * C source: upbge-blender/makesdna/DNA_windowmanager_types.h:323
 * (`enum eKeyMap_Flag : short`).
 */
model KeyMapFlags {
  modal: boolean; // KEYMAP_MODAL (1 << 0)
  user: boolean; // KEYMAP_USER (1 << 1)
  expanded: boolean; // KEYMAP_EXPANDED (1 << 2)
  children_expanded: boolean; // KEYMAP_CHILDREN_EXPANDED (1 << 3)
  diff: boolean; // KEYMAP_DIFF (1 << 4)
  user_modified: boolean; // KEYMAP_USER_MODIFIED (1 << 5)
  update: boolean; // KEYMAP_UPDATE (1 << 6)
  tool: boolean; // KEYMAP_TOOL (1 << 7)
}

/**
 * Stored in WM, the actively used key-maps.
 *
 * C source: upbge-blender/makesdna/DNA_windowmanager_types.h:418
 * (`struct wmKeyMap`).
 *
 * C-only members omitted: list pointers (next/prev), poll callbacks
 * (`poll`, `poll_modal_item`), `modal_items`.
 *
 * C field mapping: space_id = spaceid, region_id = regionid,
 * last_item_id = kmi_id.
 */
model KeyMap {
  items: KeyMapItem[];
  diff_items: KeyMapDiffItem[];
  idname: string;

  /** Same IDs as in DNA_space_types.h (C: `short spaceid`). */
  space_id: int32;

  /** C: `short regionid`. */
  region_id: int32;

  /** Optional, see wmOwnerID (C: `char owner_id[128]`). */
  owner_id: string;

  flags: KeyMapFlags;

  /** Blender stores the last assigned wmKeyMapItem id here. */
  last_item_id: int32;
}
