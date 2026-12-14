package com.zmxy.offline;

/**
 * Keyboard descriptors injected into the Ruffle WebView.
 *
 * Ruffle's web build derives the Flash key code from {@code KeyboardEvent.key}
 * plus {@code KeyboardEvent.location} (mapping type is hard-coded to "logical").
 * {@code code} is only used to pair key-down with key-up, so down and up must
 * always carry the same {@code code} and {@code location}.
 *
 * The five 技 buttons are bound to the game's five active-skill slots through
 * {@code KeyBoardControl.castActiveSkillByIndex}: 孙悟空 gets 技能1..技能5
 * (combo / run-attack / U / I / O) and 唐僧 gets 技能1..技能5 (L / U / I / O / L).
 * They use previously unbound Flash codes so the original L/U/I/O/Space keys
 * keep working for anyone with a real keyboard attached.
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

    // ---------------- player 1 (A/D/W/S + J/K + 5 skill keys + Space) ----------------
    public static final Key P1_LEFT  = new Key("a", "KeyA", 0, "左", 65);
    public static final Key P1_RIGHT = new Key("d", "KeyD", 0, "右", 68);
    public static final Key P1_UP    = new Key("w", "KeyW", 0, "上", 87);
    public static final Key P1_DOWN  = new Key("s", "KeyS", 0, "下", 83);
    public static final Key P1_ATK   = new Key("j", "KeyJ", 0, "攻", 74);
    public static final Key P1_SKILL = new Key("k", "KeyK", 0, "跳", 75);
    public static final Key P1_SK1   = new Key("g", "KeyG", 0, "技1", 71);
    public static final Key P1_SK2   = new Key("h", "KeyH", 0, "技2", 72);
    public static final Key P1_SK3   = new Key("n", "KeyN", 0, "技3", 78);
    public static final Key P1_SK4   = new Key("p", "KeyP", 0, "技4", 80);
    public static final Key P1_SK5   = new Key("q", "KeyQ", 0, "技5", 81);
    public static final Key P1_JUMP2 = new Key(" ", "Space", 0, "无双", 32);

    // ---------------- player 2 (arrows + numpad) ----------------
    public static final Key P2_LEFT  = new Key("ArrowLeft",  "ArrowLeft",  0, "左", 37);
    public static final Key P2_RIGHT = new Key("ArrowRight", "ArrowRight", 0, "右", 39);
    public static final Key P2_UP    = new Key("ArrowUp",    "ArrowUp",    0, "上", 38);
    public static final Key P2_DOWN  = new Key("ArrowDown",  "ArrowDown",  0, "下", 40);
    public static final Key P2_ATK   = new Key("1", "Numpad1", 3, "攻", 97);
    public static final Key P2_SKILL = new Key("2", "Numpad2", 3, "跳", 98);
    public static final Key P2_SK1   = new Key("b", "KeyB", 0, "技1", 66);
    public static final Key P2_SK2   = new Key("e", "KeyE", 0, "技2", 69);
    public static final Key P2_SK3   = new Key("f", "KeyF", 0, "技3", 70);
    public static final Key P2_SK4   = new Key("m", "KeyM", 0, "技4", 77);
    public static final Key P2_SK5   = new Key("r", "KeyR", 0, "技5", 82);
    public static final Key P2_JUMP2 = new Key("0", "Numpad0", 3, "无双", 96);

    // ---------------- system ----------------
    public static final Key MENU    = new Key("Escape", "Escape", 0, "菜单", 27);
    public static final Key BAG     = new Key("c", "KeyC", 0, "背包", 67);
    public static final Key SKILLWIN= new Key("v", "KeyV", 0, "技能", 86);
    public static final Key ENTER   = new Key("Enter", "Enter", 0, "确认", 13);
    public static final Key BACK    = new Key("Backspace", "Backspace", 0, "返回", 8);

    private KeyMap() {}
}
