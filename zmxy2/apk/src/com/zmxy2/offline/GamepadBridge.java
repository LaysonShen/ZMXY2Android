package com.zmxy2.offline;

import android.util.Log;
import android.view.InputDevice;
import android.view.KeyEvent;
import android.view.MotionEvent;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * Translates Android gamepad events into the Flash key descriptors used by
 * 造梦西游2. Two controllers are supported (first = 1P, second = 2P).
 *
 * Standard controller layout used by both players:
 *   A  = jump (K / Numpad2)
 *   B  = attack (J / Numpad1)
 *   X  = skill 1 (L / Numpad3)
 *   Y  = skill 2 (U / Numpad4)
 *   LB = skill 3 (I / Numpad5)
 *   RB = skill 4 (O / Numpad6)
 *   LT = rage / 无双 (Space / Numpad0)
 *   RT = magic weapon / 法宝 (H / Numpad7)   <-- extra ZMXY2 action
 *   D-pad / left stick = move
 *   START = menu (Esc), SELECT = bag (C)
 *   L3 = skills window (V), R3 = fabao window (B, ZMXY2 port extension)
 *
 * Triggers are accepted as KEYCODE_BUTTON_L2/R2 and analog axes
 * (AXIS_LTRIGGER/AXIS_RTRIGGER and AXIS_BRAKE/AXIS_GAS).
 */
public final class GamepadBridge {
    private static final String TAG = "GamepadBridge";
    private static final float DEADZONE = 0.32f;
    private static final float TRIGGER_THRESHOLD = 0.60f;

    interface KeySink {
        void onKey(KeyMap.Key key, boolean down);
    }

    private final List<Integer> controllers = new ArrayList<Integer>();
    private final Map<Integer, Integer> deviceToPlayer = new HashMap<Integer, Integer>();
    private final Set<KeyMap.Key>[] pressed = new Set[2];
    private KeySink sink;

    public GamepadBridge() {
        pressed[0] = new HashSet<KeyMap.Key>();
        pressed[1] = new HashSet<KeyMap.Key>();
    }

    public void setSink(KeySink s) {
        this.sink = s;
    }

    public void onInputDeviceAdded(int deviceId) {
        InputDevice d = InputDevice.getDevice(deviceId);
        if (!isGamepad(d)) {
            return;
        }
        if (!controllers.contains(Integer.valueOf(deviceId))) {
            controllers.add(Integer.valueOf(deviceId));
            Log.i(TAG, "gamepad added: " + deviceId + " " + d.getName());
        }
        reassign();
    }

    public void onInputDeviceRemoved(int deviceId) {
        Integer player = deviceToPlayer.get(Integer.valueOf(deviceId));
        if (player != null) {
            releasePlayer(player.intValue());
        }
        if (controllers.remove(Integer.valueOf(deviceId))) {
            Log.i(TAG, "gamepad removed: " + deviceId);
        }
        deviceToPlayer.remove(Integer.valueOf(deviceId));
        reassign();
    }

    public void reassign() {
        deviceToPlayer.clear();
        for (int i = 0; i < controllers.size() && i < 2; i++) {
            deviceToPlayer.put(controllers.get(i), Integer.valueOf(i));
        }
    }

    public int playerCount() {
        return Math.min(controllers.size(), 2);
    }

    public int playerFor(int deviceId) {
        Integer p = deviceToPlayer.get(Integer.valueOf(deviceId));
        if (p != null) {
            return p.intValue();
        }
        // Keep adb-injected / virtual gamepad events (deviceId -1) usable.
        if (deviceId < 0) {
            for (int i = 0; i < 2; i++) {
                boolean used = false;
                for (Integer v : deviceToPlayer.values()) {
                    if (v.intValue() == i) {
                        used = true;
                        break;
                    }
                }
                if (!used) {
                    deviceToPlayer.put(Integer.valueOf(deviceId), Integer.valueOf(i));
                    return i;
                }
            }
            return 0;
        }
        return -1;
    }

    private static boolean isGamepadSource(int src) {
        return (src & InputDevice.SOURCE_GAMEPAD) == InputDevice.SOURCE_GAMEPAD
                || (src & InputDevice.SOURCE_JOYSTICK) == InputDevice.SOURCE_JOYSTICK
                || (src & InputDevice.SOURCE_DPAD) == InputDevice.SOURCE_DPAD;
    }

    public boolean isGamepad(InputDevice d) {
        if (d == null) {
            return false;
        }
        int src = d.getSources();
        return (src & InputDevice.SOURCE_GAMEPAD) == InputDevice.SOURCE_GAMEPAD
                || (src & InputDevice.SOURCE_JOYSTICK) == InputDevice.SOURCE_JOYSTICK;
    }

    /** @return true when the event was consumed. */
    public boolean onKeyEvent(KeyEvent event) {
        if (!isGamepadSource(event.getSource())) {
            return false;
        }
        int player = playerFor(event.getDeviceId());
        if (player < 0) {
            return false;
        }
        int action = event.getAction();
        if (action != KeyEvent.ACTION_DOWN && action != KeyEvent.ACTION_UP) {
            return false;
        }
        if (event.getRepeatCount() > 0) {
            return true;
        }
        KeyMap.Key key = mapKey(player, event.getKeyCode());
        if (key == null) {
            return false;
        }
        emit(player, key, action == KeyEvent.ACTION_DOWN);
        return true;
    }
    /**
     * Maps a hardware-keyboard Android keycode (Bluetooth/USB or adb).
     * P1 uses A/D/W/S, J attack, K jump, L/U/I/O skills, Space rage, H fabao.
     * P2 uses arrows + numpad 1 attack, 2 jump, 3..6 skills, 0 rage, 7 fabao.
     */
    public static KeyMap.Key mapKeyboardKey(int player, int keyCode) {
        if (player == 0) {
            switch (keyCode) {
                case KeyEvent.KEYCODE_A: return KeyMap.P1_LEFT;
                case KeyEvent.KEYCODE_D: return KeyMap.P1_RIGHT;
                case KeyEvent.KEYCODE_W: return KeyMap.P1_UP;
                case KeyEvent.KEYCODE_S: return KeyMap.P1_DOWN;
                case KeyEvent.KEYCODE_J: return KeyMap.P1_ATK;
                case KeyEvent.KEYCODE_K: return KeyMap.P1_JUMP;
                case KeyEvent.KEYCODE_L: return KeyMap.P1_SK1;
                case KeyEvent.KEYCODE_U: return KeyMap.P1_SK2;
                case KeyEvent.KEYCODE_I: return KeyMap.P1_SK3;
                case KeyEvent.KEYCODE_O: return KeyMap.P1_SK4;
                case KeyEvent.KEYCODE_SPACE: return KeyMap.P1_RAGE;
                case KeyEvent.KEYCODE_H: return KeyMap.P1_FABAO;
                case KeyEvent.KEYCODE_C: return KeyMap.BAG;
                case KeyEvent.KEYCODE_V: return KeyMap.SKILLWIN;
                case KeyEvent.KEYCODE_B: return KeyMap.FABAO_WIN;
                case KeyEvent.KEYCODE_ESCAPE: return KeyMap.MENU;
                case KeyEvent.KEYCODE_ENTER: return KeyMap.ENTER;
                case KeyEvent.KEYCODE_DEL: return KeyMap.BACK;
                default: return null;
            }
        }
        switch (keyCode) {
            case KeyEvent.KEYCODE_DPAD_LEFT: return KeyMap.P2_LEFT;
            case KeyEvent.KEYCODE_DPAD_RIGHT: return KeyMap.P2_RIGHT;
            case KeyEvent.KEYCODE_DPAD_UP: return KeyMap.P2_UP;
            case KeyEvent.KEYCODE_DPAD_DOWN: return KeyMap.P2_DOWN;
            case KeyEvent.KEYCODE_1:
            case KeyEvent.KEYCODE_NUMPAD_1: return KeyMap.P2_ATK;
            case KeyEvent.KEYCODE_2:
            case KeyEvent.KEYCODE_NUMPAD_2: return KeyMap.P2_JUMP;
            case KeyEvent.KEYCODE_3:
            case KeyEvent.KEYCODE_NUMPAD_3: return KeyMap.P2_SK1;
            case KeyEvent.KEYCODE_4:
            case KeyEvent.KEYCODE_NUMPAD_4: return KeyMap.P2_SK2;
            case KeyEvent.KEYCODE_5:
            case KeyEvent.KEYCODE_NUMPAD_5: return KeyMap.P2_SK3;
            case KeyEvent.KEYCODE_6:
            case KeyEvent.KEYCODE_NUMPAD_6: return KeyMap.P2_SK4;
            case KeyEvent.KEYCODE_0:
            case KeyEvent.KEYCODE_NUMPAD_0: return KeyMap.P2_RAGE;
            case KeyEvent.KEYCODE_7:
            case KeyEvent.KEYCODE_NUMPAD_7: return KeyMap.P2_FABAO;
            default: return null;
        }
    }

    /** @return true when the event was consumed. */
    public boolean onMotionEvent(MotionEvent event) {
        if (!isGamepadSource(event.getSource())) {
            return false;
        }
        int player = playerFor(event.getDeviceId());
        if (player < 0) {
            return false;
        }
        boolean used = false;
        float hx = event.getAxisValue(MotionEvent.AXIS_HAT_X);
        float hy = event.getAxisValue(MotionEvent.AXIS_HAT_Y);
        used |= axis(player, 0, hx < -0.5f, hx > 0.5f);
        used |= axis(player, 1, hy < -0.5f, hy > 0.5f);

        float x = event.getAxisValue(MotionEvent.AXIS_X);
        float y = event.getAxisValue(MotionEvent.AXIS_Y);
        used |= axis(player, 0, x < -DEADZONE, x > DEADZONE);
        used |= axis(player, 1, y < -DEADZONE, y > DEADZONE);

        // Some controllers report triggers as AXIS_BRAKE / AXIS_GAS instead.
        float lt = Math.max(event.getAxisValue(MotionEvent.AXIS_LTRIGGER),
                event.getAxisValue(MotionEvent.AXIS_BRAKE));
        float rt = Math.max(event.getAxisValue(MotionEvent.AXIS_RTRIGGER),
                event.getAxisValue(MotionEvent.AXIS_GAS));
        KeyMap.Key ltKey = player == 0 ? KeyMap.P1_RAGE : KeyMap.P2_RAGE;
        KeyMap.Key rtKey = player == 0 ? KeyMap.P1_FABAO : KeyMap.P2_FABAO;
        if (lt > TRIGGER_THRESHOLD) {
            emit(player, ltKey, true);
            used = true;
        } else {
            used |= release(player, ltKey);
        }
        if (rt > TRIGGER_THRESHOLD) {
            emit(player, rtKey, true);
            used = true;
        } else {
            used |= release(player, rtKey);
        }
        return used;
    }
    private boolean axis(int player, int axisIndex, boolean neg, boolean pos) {
        KeyMap.Key negKey = dirKey(player, axisIndex, true);
        KeyMap.Key posKey = dirKey(player, axisIndex, false);
        boolean changed = false;
        if (neg) {
            emit(player, negKey, true);
            changed = true;
        } else {
            changed |= release(player, negKey);
        }
        if (pos) {
            emit(player, posKey, true);
            changed = true;
        } else {
            changed |= release(player, posKey);
        }
        return changed;
    }

    private static KeyMap.Key dirKey(int player, int axis, boolean negative) {
        if (player == 0) {
            if (axis == 0) {
                return negative ? KeyMap.P1_LEFT : KeyMap.P1_RIGHT;
            }
            return negative ? KeyMap.P1_UP : KeyMap.P1_DOWN;
        }
        if (axis == 0) {
            return negative ? KeyMap.P2_LEFT : KeyMap.P2_RIGHT;
        }
        return negative ? KeyMap.P2_UP : KeyMap.P2_DOWN;
    }

    private static KeyMap.Key pick(int player, KeyMap.Key p1, KeyMap.Key p2) {
        return player == 0 ? p1 : p2;
    }

    private static KeyMap.Key mapKey(int player, int keyCode) {
        switch (keyCode) {
            case KeyEvent.KEYCODE_DPAD_LEFT:
                return pick(player, KeyMap.P1_LEFT, KeyMap.P2_LEFT);
            case KeyEvent.KEYCODE_DPAD_RIGHT:
                return pick(player, KeyMap.P1_RIGHT, KeyMap.P2_RIGHT);
            case KeyEvent.KEYCODE_DPAD_UP:
                return pick(player, KeyMap.P1_UP, KeyMap.P2_UP);
            case KeyEvent.KEYCODE_DPAD_DOWN:
                return pick(player, KeyMap.P1_DOWN, KeyMap.P2_DOWN);
            case KeyEvent.KEYCODE_BUTTON_A:
                return pick(player, KeyMap.P1_JUMP, KeyMap.P2_JUMP);
            case KeyEvent.KEYCODE_BUTTON_B:
                return pick(player, KeyMap.P1_ATK, KeyMap.P2_ATK);
            case KeyEvent.KEYCODE_BUTTON_X:
                return pick(player, KeyMap.P1_SK1, KeyMap.P2_SK1);
            case KeyEvent.KEYCODE_BUTTON_Y:
                return pick(player, KeyMap.P1_SK2, KeyMap.P2_SK2);
            case KeyEvent.KEYCODE_BUTTON_L1:
                return pick(player, KeyMap.P1_SK3, KeyMap.P2_SK3);
            case KeyEvent.KEYCODE_BUTTON_R1:
                return pick(player, KeyMap.P1_SK4, KeyMap.P2_SK4);
            case KeyEvent.KEYCODE_BUTTON_L2:
                return pick(player, KeyMap.P1_RAGE, KeyMap.P2_RAGE);
            case KeyEvent.KEYCODE_BUTTON_R2:
                return pick(player, KeyMap.P1_FABAO, KeyMap.P2_FABAO);
            case KeyEvent.KEYCODE_BUTTON_START:
            case KeyEvent.KEYCODE_ESCAPE:
                return KeyMap.MENU;
            case KeyEvent.KEYCODE_BUTTON_SELECT:
                return KeyMap.BAG;
            case KeyEvent.KEYCODE_BUTTON_THUMBL:
                return KeyMap.SKILLWIN;
            case KeyEvent.KEYCODE_BUTTON_THUMBR:
                return KeyMap.FABAO_WIN;
            default:
                return null;
        }
    }

    private void emit(int player, KeyMap.Key key, boolean down) {
        boolean changed = down ? pressed[player].add(key) : pressed[player].remove(key);
        if (changed && sink != null) {
            sink.onKey(key, down);
        }
    }

    private boolean release(int player, KeyMap.Key key) {
        boolean changed = pressed[player].remove(key);
        if (changed && sink != null) {
            sink.onKey(key, false);
        }
        return changed;
    }

    private void releasePlayer(int player) {
        if (pressed[player].isEmpty()) {
            return;
        }
        List<KeyMap.Key> keys = new ArrayList<KeyMap.Key>(pressed[player]);
        pressed[player].clear();
        if (sink != null) {
            for (KeyMap.Key k : keys) {
                sink.onKey(k, false);
            }
        }
    }

    /** Releases everything (used when the app is paused or device unplugged). */
    public void releaseAll() {
        releasePlayer(0);
        releasePlayer(1);
    }
}
