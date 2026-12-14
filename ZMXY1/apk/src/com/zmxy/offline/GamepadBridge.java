package com.zmxy.offline;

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
 * Translates Android gamepad events into the Flash key descriptors the game
 * expects, keeping one controller per player.
 *
 * Player 1 keeps the original PC layout (A/D/W/S + J/K/L/U/I/O/Space).
 * Player 2 keeps the arrow keys plus the numeric keypad, which is what the
 * game's second hero listens for.
 */
public final class GamepadBridge {

    private static final String TAG = "GamepadBridge";

    /** Dead-zone applied to analogue sticks. */
    private static final float DEADZONE = 0.32f;

    interface KeySink {
        void onKey(KeyMap.Key key, boolean down);
    }

    private final List<Integer> controllers = new ArrayList<Integer>();
    private final Map<Integer, Integer> deviceToPlayer = new HashMap<Integer, Integer>();
    private final Set<KeyMap.Key>[] pressed = new Set[2];

    @SuppressWarnings("unused")
    private KeySink sink;

    public GamepadBridge() {
        pressed[0] = new HashSet<KeyMap.Key>();
        pressed[1] = new HashSet<KeyMap.Key>();
    }

    public void setSink(KeySink s) {
        this.sink = s;
    }

    /** Called for every device so a newly plugged controller is picked up. */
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
        // Injected events (`adb shell input gamepad keyevent`, some Bluetooth stacks)
        // carry deviceId -1 and a "Virtual" device. Fall back to the first free slot
        // so they still reach a player instead of being dropped.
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

    // ------------------------------------------------------------------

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
     * Maps a hardware-keyboard Android keycode. Used for Bluetooth/USB
     * keyboards and for adb-driven testing; gamepads go through
     * {@link #mapKey(int, int)} instead.
     */
    public static KeyMap.Key mapKeyboardKey(int player, int keyCode) {
        if (player == 0) {
            switch (keyCode) {
                case KeyEvent.KEYCODE_A: return KeyMap.P1_LEFT;
                case KeyEvent.KEYCODE_D: return KeyMap.P1_RIGHT;
                case KeyEvent.KEYCODE_W: return KeyMap.P1_UP;
                case KeyEvent.KEYCODE_S: return KeyMap.P1_DOWN;
                case KeyEvent.KEYCODE_J: return KeyMap.P1_ATK;
                case KeyEvent.KEYCODE_K: return KeyMap.P1_SKILL;
                case KeyEvent.KEYCODE_L: return KeyMap.P1_SK1;
                case KeyEvent.KEYCODE_U: return KeyMap.P1_SK2;
                case KeyEvent.KEYCODE_I: return KeyMap.P1_SK3;
                case KeyEvent.KEYCODE_O: return KeyMap.P1_SK4;
                case KeyEvent.KEYCODE_G: return KeyMap.P1_SK5;
                case KeyEvent.KEYCODE_SPACE: return KeyMap.P1_JUMP2;
                case KeyEvent.KEYCODE_ESCAPE: return KeyMap.MENU;
                case KeyEvent.KEYCODE_C: return KeyMap.BAG;
                case KeyEvent.KEYCODE_V: return KeyMap.SKILLWIN;
                case KeyEvent.KEYCODE_ENTER: return KeyMap.ENTER;
                default: return null;
            }
        }
        switch (keyCode) {
            case KeyEvent.KEYCODE_DPAD_LEFT: return KeyMap.P2_LEFT;
            case KeyEvent.KEYCODE_DPAD_RIGHT: return KeyMap.P2_RIGHT;
            case KeyEvent.KEYCODE_DPAD_UP: return KeyMap.P2_UP;
            case KeyEvent.KEYCODE_DPAD_DOWN: return KeyMap.P2_DOWN;
            case KeyEvent.KEYCODE_1: return KeyMap.P2_ATK;
            case KeyEvent.KEYCODE_2: return KeyMap.P2_SKILL;
            case KeyEvent.KEYCODE_3: return KeyMap.P2_SK1;
            case KeyEvent.KEYCODE_4: return KeyMap.P2_SK2;
            case KeyEvent.KEYCODE_5: return KeyMap.P2_SK3;
            case KeyEvent.KEYCODE_6: return KeyMap.P2_SK4;
            case KeyEvent.KEYCODE_B: return KeyMap.P2_SK1;
            case KeyEvent.KEYCODE_E: return KeyMap.P2_SK2;
            case KeyEvent.KEYCODE_F: return KeyMap.P2_SK3;
            case KeyEvent.KEYCODE_M: return KeyMap.P2_SK4;
            case KeyEvent.KEYCODE_R: return KeyMap.P2_SK5;
            case KeyEvent.KEYCODE_0: return KeyMap.P2_JUMP2;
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

        // Triggers: different vendors expose them on different axes.
        float lt = Math.max(event.getAxisValue(MotionEvent.AXIS_LTRIGGER),
                event.getAxisValue(MotionEvent.AXIS_BRAKE));
        float rt = Math.max(event.getAxisValue(MotionEvent.AXIS_RTRIGGER),
                event.getAxisValue(MotionEvent.AXIS_GAS));
        KeyMap.Key ltKey = player == 0 ? KeyMap.P1_SK5 : KeyMap.P2_SK5;
        KeyMap.Key rtKey = player == 0 ? KeyMap.P1_JUMP2 : KeyMap.P2_JUMP2;
        if (lt > 0.6f) {
            emit(player, ltKey, true);
            used = true;
        } else {
            used |= release(player, ltKey);
        }
        if (rt > 0.6f) {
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

    // ------------------------------------------------------------------

    private static KeyMap.Key mapKey(int player, int keyCode) {
        if (player == 0) {
            switch (keyCode) {
                case KeyEvent.KEYCODE_DPAD_LEFT:
                    return KeyMap.P1_LEFT;
                case KeyEvent.KEYCODE_DPAD_RIGHT:
                    return KeyMap.P1_RIGHT;
                case KeyEvent.KEYCODE_DPAD_UP:
                    return KeyMap.P1_UP;
                case KeyEvent.KEYCODE_BUTTON_A:
                    return KeyMap.P1_SKILL;
                case KeyEvent.KEYCODE_BUTTON_B:
                    return KeyMap.P1_ATK;
                case KeyEvent.KEYCODE_DPAD_DOWN:
                    return KeyMap.P1_DOWN;
                case KeyEvent.KEYCODE_BUTTON_X:
                    return KeyMap.P1_SK1;
                case KeyEvent.KEYCODE_BUTTON_Y:
                    return KeyMap.P1_SK2;
                case KeyEvent.KEYCODE_BUTTON_L1:
                    return KeyMap.P1_SK3;
                case KeyEvent.KEYCODE_BUTTON_R1:
                    return KeyMap.P1_SK4;
                case KeyEvent.KEYCODE_BUTTON_L2:
                    return KeyMap.P1_SK5;
                case KeyEvent.KEYCODE_BUTTON_R2:
                    return KeyMap.P1_JUMP2;
                case KeyEvent.KEYCODE_BUTTON_START:
                    return KeyMap.MENU;
                case KeyEvent.KEYCODE_BUTTON_SELECT:
                    return KeyMap.BAG;
                case KeyEvent.KEYCODE_BUTTON_THUMBL:
                case KeyEvent.KEYCODE_BUTTON_THUMBR:
                    return KeyMap.SKILLWIN;
                case KeyEvent.KEYCODE_ESCAPE:
                    return KeyMap.MENU;
                default:
                    return null;
            }
        }
        switch (keyCode) {
            case KeyEvent.KEYCODE_DPAD_LEFT:
                return KeyMap.P2_LEFT;
            case KeyEvent.KEYCODE_DPAD_RIGHT:
                return KeyMap.P2_RIGHT;
            case KeyEvent.KEYCODE_DPAD_UP:
                return KeyMap.P2_UP;
            case KeyEvent.KEYCODE_BUTTON_A:
                return KeyMap.P2_SKILL;
            case KeyEvent.KEYCODE_BUTTON_B:
                return KeyMap.P2_ATK;
            case KeyEvent.KEYCODE_DPAD_DOWN:
                return KeyMap.P2_DOWN;
            case KeyEvent.KEYCODE_BUTTON_X:
                return KeyMap.P2_SK1;
            case KeyEvent.KEYCODE_BUTTON_Y:
                return KeyMap.P2_SK2;
            case KeyEvent.KEYCODE_BUTTON_L1:
                return KeyMap.P2_SK3;
            case KeyEvent.KEYCODE_BUTTON_R1:
                return KeyMap.P2_SK4;
            case KeyEvent.KEYCODE_BUTTON_L2:
                return KeyMap.P2_SK5;
            case KeyEvent.KEYCODE_BUTTON_R2:
                return KeyMap.P2_JUMP2;
            case KeyEvent.KEYCODE_BUTTON_START:
                return KeyMap.MENU;
            case KeyEvent.KEYCODE_BUTTON_SELECT:
                return KeyMap.BAG;
            case KeyEvent.KEYCODE_BUTTON_THUMBL:
            case KeyEvent.KEYCODE_BUTTON_THUMBR:
                return KeyMap.SKILLWIN;
            case KeyEvent.KEYCODE_ESCAPE:
                return KeyMap.MENU;
            default:
                return null;
        }
    }

    // ------------------------------------------------------------------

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

    /** Releases everything (used when the app is paused). */
    public void releaseAll() {
        pressed[0].clear();
        pressed[1].clear();
    }
}
