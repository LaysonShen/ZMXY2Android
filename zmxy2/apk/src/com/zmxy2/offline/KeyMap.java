package com.zmxy2.offline;

/**
 * Keyboard descriptors injected into the Ruffle WebView.
 *
 * Ruffle's web build derives the Flash key code from {@code KeyboardEvent.key}
 * plus {@code KeyboardEvent.location}; {@code code} pairs key-down with key-up.
 * The descriptors below mirror the original 造梦西游2 Flash input table:
 *
 *   P1: A/D/W/S move, J attack, K jump, L/U/I/O active skills,
 *       Space rage (无双), H magic weapon (法宝), C bag, V skills, B fabao panel.
 *   P2: arrows move, numpad 1 attack, 2 jump, 3..6 skills, 0 rage, 7 fabao.
 *
 * The extra H key is a real 造梦西游2 action, not a renamed skill key.  It is
 * mapped to the on-screen 法宝 button and to gamepad RT (and the trigger axis).
 */
public final class KeyMap {

    public static final class Key {
        public final String key;      // DOM KeyboardEvent.key
        public final String code;     // DOM KeyboardEvent.code
        public final int location;    // 0 = Standard, 3 = Numpad
        public final String label;
        public final int flashCode;   // informational

        Key(String key, String code, int location, String label, int flashCode) {
            this.key = key;
            this.code = code;
            this.location = location;
            this.label = label;
            this.flashCode = flashCode;
        }
    }

    // ---------------- player 1: A/D/W/S + J/K + L/U/I/O + Space + H ----------------
    public static final Key P1_LEFT  = new Key("a", "KeyA", 0, "左", 65);
    public static final Key P1_RIGHT = new Key("d", "KeyD", 0, "右", 68);
    public static final Key P1_UP    = new Key("w", "KeyW", 0, "上", 87);
    public static final Key P1_DOWN  = new Key("s", "KeyS", 0, "下", 83);
    public static final Key P1_ATK   = new Key("j", "KeyJ", 0, "攻", 74);
    public static final Key P1_JUMP  = new Key("k", "KeyK", 0, "跳", 75);
    public static final Key P1_SK1   = new Key("l", "KeyL", 0, "技1", 76);
    public static final Key P1_SK2   = new Key("u", "KeyU", 0, "技2", 85);
    public static final Key P1_SK3   = new Key("i", "KeyI", 0, "技3", 73);
    public static final Key P1_SK4   = new Key("o", "KeyO", 0, "技4", 79);
    public static final Key P1_RAGE  = new Key(" ", "Space", 0, "无双", 32);
    public static final Key P1_FABAO = new Key("h", "KeyH", 0, "法宝", 72);

    // ---------------- player 2: arrows + numpad 1..7/0 ----------------
    public static final Key P2_LEFT  = new Key("ArrowLeft",  "ArrowLeft",  0, "左", 37);
    public static final Key P2_RIGHT = new Key("ArrowRight", "ArrowRight", 0, "右", 39);
    public static final Key P2_UP    = new Key("ArrowUp",    "ArrowUp",    0, "上", 38);
    public static final Key P2_DOWN  = new Key("ArrowDown",  "ArrowDown",  0, "下", 40);
    public static final Key P2_ATK   = new Key("1", "Numpad1", 3, "攻", 97);
    public static final Key P2_JUMP  = new Key("2", "Numpad2", 3, "跳", 98);
    public static final Key P2_SK1   = new Key("3", "Numpad3", 3, "技1", 99);
    public static final Key P2_SK2   = new Key("4", "Numpad4", 3, "技2", 100);
    public static final Key P2_SK3   = new Key("5", "Numpad5", 3, "技3", 101);
    public static final Key P2_SK4   = new Key("6", "Numpad6", 3, "技4", 102);
    public static final Key P2_RAGE  = new Key("0", "Numpad0", 3, "无双", 96);
    public static final Key P2_FABAO = new Key("7", "Numpad7", 3, "法宝", 103);

    // ---------------- system / menu keys ----------------
    public static final Key MENU      = new Key("Escape", "Escape", 0, "菜单", 27);
    public static final Key BAG       = new Key("c", "KeyC", 0, "背包", 67);
    public static final Key SKILLWIN  = new Key("v", "KeyV", 0, "技能", 86);
    public static final Key FABAO_WIN = new Key("b", "KeyB", 0, "法宝栏", 66);
    public static final Key ENTER     = new Key("Enter", "Enter", 0, "确认", 13);
    public static final Key BACK      = new Key("Backspace", "Backspace", 0, "返回", 8);

    private KeyMap() {}
}
