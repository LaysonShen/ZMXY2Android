package com.zmxy2.offline;

import android.content.Context;
import android.content.SharedPreferences;
import android.graphics.Canvas;
import android.graphics.Color;
import android.graphics.DashPathEffect;
import android.graphics.Paint;
import android.graphics.RectF;
import android.util.AttributeSet;
import android.util.TypedValue;
import android.view.MotionEvent;
import android.view.View;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * On-screen controls, laid out the way 王者荣耀 does it.
 *
 * Left side  : four direction buttons labelled W / A / S / D (no analogue stick).
 * Right side : a big attack button with the six skill buttons arranged on a
 *              quarter circle around it. Every button has the same size and the
 *              arc is kept tight.
 *
 * Everything lives inside the black letterbox columns so the game picture is
 * never covered.
 *
 * The layout is not hard-coded: in edit mode every button can be dragged to a
 * new position and the whole set can be resized with a slider. Positions are
 * stored as fractions of the view size, so they survive a resolution change,
 * and are persisted in SharedPreferences.
 *
 * Multi-touch: every pointer is tracked independently. A touch that lands in a
 * control zone is always consumed by this view, so the whole gesture stays with
 * us and a second finger on another button is delivered as ACTION_POINTER_DOWN
 * instead of being swallowed by the WebView. Touches outside the zones fall
 * through so the game's own menus remain tappable.
 */
public final class ControlsView extends View {

    public interface KeySink {
        void onKey(KeyMap.Key key, boolean down);
    }

    private static final class Btn {
        final RectF rect = new RectF();
        KeyMap.Key key;
        String label;
        String id;
    }

    private static final class Cluster {
        int index;
        int player;
        final List<Btn> buttons = new ArrayList<Btn>();
    }

    private static final String PREFS = "zmxy2_controls";
    private static final float MIN_SCALE = 0.6f;
    private static final float MAX_SCALE = 1.6f;

    private final List<Cluster> clusters = new ArrayList<Cluster>();
    private final Map<Integer, Btn> pointerMap = new HashMap<Integer, Btn>();
    private final Map<KeyMap.Key, Integer> pressed = new HashMap<KeyMap.Key, Integer>();
    /** button id ("player:domKey") -> {x, y} as fractions of the view size. */
    private final Map<String, float[]> saved = new HashMap<String, float[]>();

    private final Paint fillPaint = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Paint strokePaint = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Paint editPaint = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Paint textPaint = new Paint(Paint.ANTI_ALIAS_FLAG);

    private KeySink sink;
    private SharedPreferences prefs;
    private boolean twoPlayer = false;
    private boolean visible = true;
    private boolean editMode = false;
    private float sizeScale = 1f;
    private float effectiveScale = 1f;
    private int w, h;
    private float blackX = 24f;
    private float blackY = 24f;

    private Btn dragBtn;
    private int dragPointer = -1;

    public ControlsView(Context context) {
        super(context);
        init();
    }

    public ControlsView(Context context, AttributeSet attrs) {
        super(context, attrs);
        init();
    }

    private void init() {
        setClickable(true);
        setFocusable(false);
        strokePaint.setStyle(Paint.Style.STROKE);
        strokePaint.setStrokeWidth(TypedValue.applyDimension(
                TypedValue.COMPLEX_UNIT_DIP, 1.5f, getResources().getDisplayMetrics()));
        editPaint.setStyle(Paint.Style.STROKE);
        editPaint.setStrokeWidth(TypedValue.applyDimension(
                TypedValue.COMPLEX_UNIT_DIP, 1.5f, getResources().getDisplayMetrics()));
        editPaint.setColor(Color.argb(220, 120, 200, 255));
        editPaint.setPathEffect(new DashPathEffect(new float[]{8f, 6f}, 0f));
        textPaint.setColor(Color.WHITE);
        textPaint.setTextAlign(Paint.Align.CENTER);
        textPaint.setFakeBoldText(true);
    }

    public void setSink(KeySink s) {
        this.sink = s;
    }

    // ------------------------------------------------------------------
    // layout persistence

    /** Bump whenever the default button set changes, so stale positions are ignored. */
    private static final int LAYOUT_VERSION = 3;

    /** Loads the saved layout. Call once, before the first rebuild. */
    public void loadLayout(SharedPreferences p) {
        this.prefs = p;
        saved.clear();
        sizeScale = clampScale(p.getFloat("size", 1f));
        if (p.getInt("layoutVersion", 0) != LAYOUT_VERSION) {
            // Buttons were added/renamed: previously saved coordinates no longer
            // correspond to the same keys, so start from the defaults.
            p.edit().putInt("layoutVersion", LAYOUT_VERSION).apply();
            rebuild();
            return;
        }
        Map<String, ?> all = p.getAll();
        for (Map.Entry<String, ?> en : all.entrySet()) {
            String name = en.getKey();
            if (!name.startsWith("pos_") || !(en.getValue() instanceof String)) {
                continue;
            }
            String[] parts = String.valueOf(en.getValue()).split(",");
            if (parts.length != 2) {
                continue;
            }
            try {
                saved.put(name.substring(4),
                        new float[]{Float.parseFloat(parts[0]), Float.parseFloat(parts[1])});
            } catch (NumberFormatException ignored) {
                // a corrupt entry is simply ignored
            }
        }
    }

    public void saveLayout() {
        if (prefs == null) {
            return;
        }
        SharedPreferences.Editor ed = prefs.edit();
        ed.putInt("layoutVersion", LAYOUT_VERSION);
        ed.putFloat("size", effectiveScale);
        for (Map.Entry<String, float[]> en : saved.entrySet()) {
            ed.putString("pos_" + en.getKey(),
                    Float.toString(en.getValue()[0]) + "," + Float.toString(en.getValue()[1]));
        }
        ed.apply();
        android.util.Log.i("ZMXY2", "layout saved: " + saved.size() + " buttons, scale=" + sizeScale);
    }

    public void resetLayout() {
        saved.clear();
        sizeScale = 1f;
        if (prefs != null) {
            prefs.edit().clear().apply();
        }
        rebuild();
        invalidate();
    }

    public float getSizeScale() {
        return sizeScale;
    }

    /** progress 0..100 -> MIN_SCALE..MAX_SCALE */
    public void setSizeProgress(int progress) {
        float t = Math.max(0f, Math.min(100f, progress)) / 100f;
        sizeScale = clampScale(MIN_SCALE + t * (MAX_SCALE - MIN_SCALE));
        rebuild();
        invalidate();
    }

    public int getSizeProgress() {
        float t = (effectiveScale - MIN_SCALE) / (MAX_SCALE - MIN_SCALE);
        return Math.round(Math.max(0f, Math.min(1f, t)) * 100f);
    }

    private static float clampScale(float s) {
        if (Float.isNaN(s)) {
            return 1f;
        }
        return Math.max(MIN_SCALE, Math.min(MAX_SCALE, s));
    }

    public void setEditMode(boolean e) {
        editMode = e;
        dragBtn = null;
        dragPointer = -1;
        invalidate();
    }

    public boolean isEditMode() {
        return editMode;
    }

    // ------------------------------------------------------------------

    public void setTwoPlayer(boolean two) {
        if (twoPlayer != two) {
            twoPlayer = two;
            releaseAll();
            rebuild();
            invalidate();
        }
    }

    public boolean isTwoPlayer() {
        return twoPlayer;
    }

    /** Width of the black letterbox column on each side of the game picture. */
    public float blackX() {
        return blackX;
    }

    public void setVisibleOverlay(boolean v) {
        visible = v;
        releaseAll();
        invalidate();
    }

    public boolean isVisibleOverlay() {
        return visible;
    }

    @Override
    protected void onSizeChanged(int nw, int nh, int oldw, int oldh) {
        super.onSizeChanged(nw, nh, oldw, oldh);
        this.w = nw;
        this.h = nh;
        rebuild();
        android.util.Log.i("ZMXY2", "ControlsView size " + nw + "x" + nh
                + " clusters=" + clusters.size() + " visible=" + visible
                + " edit=" + editMode + " scale=" + sizeScale
                + " blackX=" + blackX + " blackY=" + blackY);
    }

    // ------------------------------------------------------------------

    private void rebuild() {
        // Drop every held key first: the geometry is about to change, so a key
        // left "down" would otherwise stay latched until the next touch.
        releaseAll();
        clusters.clear();
        pointerMap.clear();

        // The SWF stage is 940x590 and Ruffle scales it with "showAll", so the
        // black bars are whatever is left over. The on-screen controls live in
        // those bars and never cover the game picture.
        float scale = Math.min(w / 940f, h / 590f);
        float canvasW = 940f * scale;
        float canvasH = 590f * scale;
        blackX = Math.max((w - canvasW) / 2f, 16f);
        blackY = Math.max((h - canvasH) / 2f, 0f);

        // Neighbouring skill buttons touch when arcR = r / sin(half step); the
        // whole arc (arcR + r) has to fit inside the right black column, and the
        // D-pad (2*step + 2r) inside the left one. Both bound the button radius.
        float r0 = (blackX - 8f) / 10.5f;
        r0 = Math.max(22f, Math.min(r0, 60f));
        float maxR = Math.min(blackX * 0.5f / 3.7f, (blackX - 8f) / 10.0f);
        maxR = Math.max(maxR, r0 * MIN_SCALE);
        float fitScale = Math.max(MIN_SCALE, Math.min(sizeScale, maxR / r0));
        float r = r0 * fitScale;
        effectiveScale = fitScale;

        if (twoPlayer) {
            clusters.add(buildPlayer(0, h * 0.78f, r));
            clusters.add(buildPlayer(1, h * 0.40f, r));
        } else {
            clusters.add(buildPlayer(0, h * 0.78f, r));
        }
    }

    private Cluster buildPlayer(int player, float yCenter, float r) {
        Cluster c = new Cluster();
        c.index = clusters.size();
        c.player = player;

        // ---- direction pad: bottom of the LEFT black column ---------------
        float padCx = blackX * 0.5f;
        float step = Math.min(r * 2.7f, Math.max(blackX * 0.5f - r, r));
        KeyMap.Key upKey = player == 0 ? KeyMap.P1_UP : KeyMap.P2_UP;
        KeyMap.Key downKey = player == 0 ? KeyMap.P1_DOWN : KeyMap.P2_DOWN;
        KeyMap.Key leftKey = player == 0 ? KeyMap.P1_LEFT : KeyMap.P2_LEFT;
        KeyMap.Key rightKey = player == 0 ? KeyMap.P1_RIGHT : KeyMap.P2_RIGHT;
        add(c, upKey, "W", padCx, yCenter - step, r);
        add(c, leftKey, "A", padCx - step, yCenter, r);
        add(c, rightKey, "D", padCx + step, yCenter, r);
        add(c, downKey, "S", padCx, yCenter + step, r);

        // ---- attack button with skills on a quarter circle -----------------
        float atCx = w - r - 6f;
        add(c, player == 0 ? KeyMap.P1_ATK : KeyMap.P2_ATK, "攻", atCx, yCenter, r);

        // 跳 + 技1..技4 + 无双 + 法宝(H), same order for both players.
        KeyMap.Key[] skills = player == 0
                ? new KeyMap.Key[]{KeyMap.P1_JUMP, KeyMap.P1_SK1, KeyMap.P1_SK2,
                        KeyMap.P1_SK3, KeyMap.P1_SK4, KeyMap.P1_RAGE, KeyMap.P1_FABAO}
                : new KeyMap.Key[]{KeyMap.P2_JUMP, KeyMap.P2_SK1, KeyMap.P2_SK2,
                        KeyMap.P2_SK3, KeyMap.P2_SK4, KeyMap.P2_RAGE, KeyMap.P2_FABAO};
        String[] labels = {"跳", "技1", "技2", "技3", "技4", "无双", "法宝"};
        // Quarter circle split into 6 gaps of 15 degrees. arcR = r / sin(7.5 deg)
        // makes neighbouring buttons just touch; it is clamped so the whole arc
        // stays inside the right black column.
        float arcR = Math.min(r / (float) Math.sin(Math.toRadians(7.5)) * 1.03f,
                Math.max(blackX - r - 8f, r * 2f));
        for (int i = 0; i < skills.length; i++) {
            double ang = Math.toRadians(180.0 + i * 15.0);
            float bx = (float) (atCx + arcR * Math.cos(ang));
            float by = (float) (yCenter + arcR * Math.sin(ang));
            add(c, skills[i], labels[i], bx, by, r);
        }
        return c;
    }

    private void add(Cluster c, KeyMap.Key key, String label, float cx, float cy, float r) {
        String id = c.player + ":" + key.key;
        float[] sv = saved.get(id);
        if (sv != null && w > 0 && h > 0) {
            cx = sv[0] * w;
            cy = sv[1] * h;
        }
        Btn b = new Btn();
        b.key = key;
        b.label = label;
        b.id = id;
        b.rect.set(cx - r, cy - r, cx + r, cy + r);
        c.buttons.add(b);
    }

    // ------------------------------------------------------------------

    @Override
    public boolean onTouchEvent(MotionEvent event) {
        final int action = event.getActionMasked();
        if (!visible) {
            return false;
        }
        final int index = event.getActionIndex();
        final int pointerId = event.getPointerId(index);
        final float x = event.getX(index);
        final float y = event.getY(index);

        if (editMode) {
            return onEditTouch(action, pointerId, x, y);
        }

        switch (action) {
            case MotionEvent.ACTION_DOWN:
            case MotionEvent.ACTION_POINTER_DOWN: {
                Btn b = hit(x, y);
                if (b != null) {
                    pointerMap.put(Integer.valueOf(pointerId), b);
                    press(b.key, true);
                    return true;
                }
                // Inside a control zone but not on a control: still take the
                // gesture so a second finger on a real button reaches us too.
                if (inControlZone(x, y)) {
                    return true;
                }
                return false;
            }
            case MotionEvent.ACTION_MOVE: {
                boolean handled = false;
                for (int i = 0; i < event.getPointerCount(); i++) {
                    int id = event.getPointerId(i);
                    float px = event.getX(i);
                    float py = event.getY(i);
                    Btn b = pointerMap.get(Integer.valueOf(id));
                    if (b == null) {
                        continue;
                    }
                    if (b.rect.contains(px, py)) {
                        if (!isDown(b.key)) {
                            press(b.key, true);
                        }
                    } else if (isDown(b.key)) {
                        press(b.key, false);
                    }
                    handled = true;
                }
                return handled;
            }
            case MotionEvent.ACTION_UP:
            case MotionEvent.ACTION_POINTER_UP: {
                Btn b = pointerMap.remove(Integer.valueOf(pointerId));
                if (b != null) {
                    press(b.key, false);
                    return true;
                }
                return false;
            }
            case MotionEvent.ACTION_CANCEL:
                releaseAll();
                pointerMap.clear();
                return true;
            default:
                return false;
        }
    }

    /** Edit mode: drag a button to move it. */
    private boolean onEditTouch(int action, int pointerId, float x, float y) {
        switch (action) {
            case MotionEvent.ACTION_DOWN:
            case MotionEvent.ACTION_POINTER_DOWN: {
                Btn b = hit(x, y);
                if (b != null) {
                    dragBtn = b;
                    dragPointer = pointerId;
                    invalidate();
                    return true;
                }
                return false;
            }
            case MotionEvent.ACTION_MOVE: {
                if (dragBtn != null && pointerId == dragPointer) {
                    float r = dragBtn.rect.width() / 2f;
                    float cx = Math.max(r, Math.min(w - r, x));
                    float cy = Math.max(r, Math.min(h - r, y));
                    dragBtn.rect.set(cx - r, cy - r, cx + r, cy + r);
                    saved.put(dragBtn.id, new float[]{cx / w, cy / h});
                    invalidate();
                    return true;
                }
                return false;
            }
            case MotionEvent.ACTION_UP:
            case MotionEvent.ACTION_POINTER_UP: {
                if (pointerId == dragPointer) {
                    dragBtn = null;
                    dragPointer = -1;
                    saveLayout();
                    invalidate();
                    return true;
                }
                return false;
            }
            case MotionEvent.ACTION_CANCEL:
                dragBtn = null;
                dragPointer = -1;
                return true;
            default:
                return false;
        }
    }

    /** True when the point is close enough to a button that this gesture is ours. */
    private boolean inControlZone(float x, float y) {
        for (Cluster c : clusters) {
            for (Btn b : c.buttons) {
                float dx = x - b.rect.centerX();
                float dy = y - b.rect.centerY();
                float rr = b.rect.width() * 0.5f * 1.25f;
                if (dx * dx + dy * dy <= rr * rr) {
                    return true;
                }
            }
        }
        return false;
    }

    private Btn hit(float x, float y) {
        Btn found = null;
        for (Cluster c : clusters) {
            for (int i = c.buttons.size() - 1; i >= 0; i--) {
                Btn b = c.buttons.get(i);
                if (b.rect.contains(x, y)) {
                    if (found == null || b.rect.width() * b.rect.height()
                            < found.rect.width() * found.rect.height()) {
                        found = b;
                    }
                }
            }
        }
        return found;
    }

    // ------------------------------------------------------------------

    private boolean isDown(KeyMap.Key k) {
        Integer n = pressed.get(k);
        return n != null && n.intValue() > 0;
    }

    private void press(KeyMap.Key k, boolean down) {
        Integer n = pressed.get(k);
        int count = n == null ? 0 : n.intValue();
        if (down) {
            if (count > 0) {
                pressed.put(k, Integer.valueOf(count + 1));
                return;
            }
            pressed.put(k, Integer.valueOf(1));
        } else {
            if (count > 1) {
                pressed.put(k, Integer.valueOf(count - 1));
                return;
            }
            pressed.remove(k);
        }
        android.util.Log.i("ZMXY2", "overlay key " + k.label + " down=" + down);
        if (sink != null) {
            sink.onKey(k, down);
        }
        invalidate();
    }

    /** Releases all held on-screen keys and clears pointer tracking. */
    public void releaseAllKeys() {
        releaseAll();
        pointerMap.clear();
        invalidate();
    }

    private void releaseAll() {
        if (pressed.isEmpty()) {
            return;
        }
        List<KeyMap.Key> keys = new ArrayList<KeyMap.Key>(pressed.keySet());
        pressed.clear();
        if (sink != null) {
            for (KeyMap.Key k : keys) {
                sink.onKey(k, false);
            }
        }
    }

    // ------------------------------------------------------------------

    @Override
    protected void onDraw(Canvas canvas) {
        super.onDraw(canvas);
        if (!visible) {
            return;
        }
        for (Cluster c : clusters) {
            for (Btn b : c.buttons) {
                boolean on = isDown(b.key);
                boolean fabao = b.key == KeyMap.P1_FABAO || b.key == KeyMap.P2_FABAO;
                fillPaint.setColor(on
                        ? getResources().getColor(R.color.overlay_active, null)
                        : getResources().getColor(fabao ? R.color.overlay_fabao : R.color.overlay_btn, null));
                canvas.drawOval(b.rect, fillPaint);
                if (editMode) {
                    canvas.drawOval(b.rect, editPaint);
                } else {
                    strokePaint.setColor(on ? Color.WHITE
                            : (fabao ? Color.rgb(255, 224, 140) : Color.argb(180, 255, 255, 255)));
                    canvas.drawOval(b.rect, strokePaint);
                }
                textPaint.setColor(fabao && !on ? Color.rgb(255, 236, 179) : Color.WHITE);
                textPaint.setTextSize(b.rect.width() * 0.36f);
                Paint.FontMetrics fm = textPaint.getFontMetrics();
                float ty = b.rect.centerY() - (fm.ascent + fm.descent) / 2f;
                canvas.drawText(b.label, b.rect.centerX(), ty, textPaint);
            }
        }
        if (editMode) {
            textPaint.setTextSize(TypedValue.applyDimension(
                    TypedValue.COMPLEX_UNIT_SP, 12f, getResources().getDisplayMetrics()));
            textPaint.setColor(Color.WHITE);
            canvas.drawText("编辑模式：拖动按钮调整位置", blackX() + 6f, blackY + 24f, textPaint);
        }
    }
}
