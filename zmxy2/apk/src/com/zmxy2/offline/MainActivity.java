package com.zmxy2.offline;

import android.annotation.SuppressLint;
import android.app.Activity;
import android.content.Context;
import android.content.SharedPreferences;
import android.hardware.input.InputManager;
import android.graphics.Color;
import android.os.Build;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.util.Log;
import android.view.Display;
import android.view.InputDevice;
import android.view.InputEvent;
import android.view.KeyEvent;
import android.view.MotionEvent;
import android.view.View;
import android.view.ViewGroup;
import android.view.WindowInsets;
import android.view.WindowInsetsController;
import android.view.WindowManager;
import android.webkit.WebChromeClient;
import android.webkit.WebResourceRequest;
import android.webkit.WebResourceError;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.webkit.ValueCallback;
import android.widget.Button;
import android.widget.FrameLayout;
import android.widget.LinearLayout;
import android.widget.Toast;

import java.util.Locale;

/**
 * Hosts the Ruffle web build and feeds it gamepad / touch input.
 *
 * The game itself (a patched 造梦西游2 main SWF plus its companion SWFs) is
 * served from APK assets over a loopback HTTP server, so nothing is fetched
 * from the network and the game runs fully offline.
 */
public final class MainActivity extends Activity {

    private static final String TAG = "ZMXY2";
    private static final String PREFS_NAME = "zmxy2_settings";
    private static final String PREF_SHENMO = "shenmo_enabled";
    private WebView webView;
    private ControlsView controls;
    private GamepadBridge gamepad;
    private AssetServer startedServer;
    private final Handler mainHandler = new Handler(Looper.getMainLooper());

    private Button toggleControls;
    private Button toggleMode;
    private Button toggleShenmo;
    private Button toggleEdit;
    private LinearLayout editPanel;
    private android.widget.SeekBar sizeSeek;
    private boolean shenmoEnabled;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        AssetServer.bindAssets(getAssets());

        FrameLayout root = (FrameLayout) View.inflate(this, R.layout.activity_main, null);
        webView = (WebView) root.findViewById(R.id.web);
        controls = new ControlsView(this);
        controls.loadLayout(getSharedPreferences("zmxy2_controls", Context.MODE_PRIVATE));
        controls.setVisibleOverlay(true);
        controls.setLayoutParams(new FrameLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT));
        root.addView(controls);
        shenmoEnabled = getSharedPreferences(PREFS_NAME, MODE_PRIVATE)
                .getBoolean(PREF_SHENMO, false);
        addTopButtons(root);
        setContentView(root);

        setupImmersive();
        setupHighRefreshRate();
        setupWebView();

        gamepad = new GamepadBridge();
        gamepad.setSink(new GamepadBridge.KeySink() {
            @Override
            public void onKey(KeyMap.Key key, boolean down) {
                sendKey(key, down);
            }
        });
        controls.setSink(new ControlsView.KeySink() {
            @Override
            public void onKey(KeyMap.Key key, boolean down) {
                sendKey(key, down);
            }
        });

        InputManager im = (InputManager) getSystemService(Context.INPUT_SERVICE);
        if (im != null) {
            im.registerInputDeviceListener(new InputManager.InputDeviceListener() {
                @Override
                public void onInputDeviceAdded(int deviceId) {
                    gamepad.onInputDeviceAdded(deviceId);
                    Log.i(TAG, "gamepad added: " + deviceId + " count=" + gamepad.playerCount());
                }

                @Override
                public void onInputDeviceRemoved(int deviceId) {
                    gamepad.onInputDeviceRemoved(deviceId);
                    Log.i(TAG, "gamepad removed: " + deviceId + " count=" + gamepad.playerCount());
                }

                @Override
                public void onInputDeviceChanged(int deviceId) {
                }
            }, mainHandler);
        }
    }

    // ------------------------------------------------------------------

    private void startServerAndLoad() {
        try {
            startedServer = new AssetServer(getAssets());
            int port = startedServer.start();
            String url = "http://127.0.0.1:" + port + "/player.html";
            Log.i(TAG, "loading " + url);
            webView.loadUrl(url);
        } catch (Exception e) {
            Log.e(TAG, "failed to start asset server", e);
            Toast.makeText(this, "启动失败: " + e, Toast.LENGTH_LONG).show();
        }
    }

    @SuppressLint("SetJavaScriptEnabled")
    private void setupWebView() {
        WebSettings s = webView.getSettings();
        s.setJavaScriptEnabled(true);
        s.setDomStorageEnabled(true);
        s.setDatabaseEnabled(true);
        s.setAllowFileAccess(false);
        s.setAllowContentAccess(false);
        s.setMediaPlaybackRequiresUserGesture(false);
        s.setCacheMode(WebSettings.LOAD_DEFAULT);
        s.setUseWideViewPort(true);
        s.setLoadWithOverviewMode(false);
        s.setSupportZoom(false);
        s.setDisplayZoomControls(false);
        s.setBuiltInZoomControls(false);
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            s.setAlgorithmicDarkeningAllowed(false);
        }
        webView.setBackgroundColor(Color.BLACK);
        webView.setWebContentsDebuggingEnabled(true);

        webView.setWebViewClient(new WebViewClient() {
            @Override
            public android.webkit.WebResourceResponse shouldInterceptRequest(
                    WebView view, WebResourceRequest request) {
                // Offline guard: the SWF contains optional 4399 points/activity
                // requests. Keep every non-loopback request inside the APK.
                android.net.Uri uri = request.getUrl();
                String host = uri == null ? null : uri.getHost();
                if (host != null && !"127.0.0.1".equals(host) && !"localhost".equals(host)) {
                    Log.d(TAG, "offline block: " + uri);
                    return new android.webkit.WebResourceResponse(
                            "text/plain", "utf-8", 404, "Offline",
                            new java.util.HashMap<String, String>(),
                            new java.io.ByteArrayInputStream(new byte[0]));
                }
                return super.shouldInterceptRequest(view, request);
            }

            @Override
            public void onPageFinished(WebView view, String url) {
                Log.i(TAG, "page finished: " + url);
                view.evaluateJavascript("zmxyDebug()", new ValueCallback<String>() {
                    @Override
                    public void onReceiveValue(String value) {
                        Log.i(TAG, "geom: " + value);
                    }
                });
                applyShenmoState();
            }

            @Override
            public void onReceivedError(WebView view, WebResourceRequest request,
                                        WebResourceError error) {
                if (request.isForMainFrame()) {
                    Log.e(TAG, "page error: " + error);
                }
            }
        });
        webView.setWebChromeClient(new WebChromeClient() {
            @Override
            public boolean onConsoleMessage(android.webkit.ConsoleMessage msg) {
                Log.d(TAG, "web: " + msg.message() + " @" + msg.lineNumber());
                return true;
            }
        });

        startServerAndLoad();
    }

    // ------------------------------------------------------------------

    private void addTopButtons(FrameLayout root) {
        final LinearLayout bar = new LinearLayout(this);
        bar.setOrientation(LinearLayout.VERTICAL);
        FrameLayout.LayoutParams lp = new FrameLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        lp.gravity = android.view.Gravity.TOP | android.view.Gravity.END;
        int m = (int) (getResources().getDisplayMetrics().density * 8);
        lp.topMargin = m;
        lp.rightMargin = m;
        bar.setLayoutParams(lp);

        toggleControls = smallButton("按键");
        toggleControls.setAlpha(1f);
        toggleControls.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                boolean next = !controls.isVisibleOverlay();
                controls.setVisibleOverlay(next);
                Log.i(TAG, "overlay visible=" + next);
                toggleControls.setAlpha(next ? 1f : 0.4f);
            }
        });
        toggleMode = smallButton("单人");
        toggleMode.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                boolean two = !controls.isTwoPlayer();
                controls.setTwoPlayer(two);
                toggleMode.setText(two ? "双人" : "单人");
                Toast.makeText(MainActivity.this,
                        two ? "双人模式：左侧按键控制 1P，右侧控制 2P" : "单人模式",
                        Toast.LENGTH_SHORT).show();
            }
        });
        bar.addView(toggleControls);
        bar.addView(toggleMode);
        bar.addView(buildShenmoButton());
        bar.addView(buildEditButton());
        bar.addView(buildEditPanel());
        root.addView(bar);

        // The bar sits in the black letterbox column at the top right, so it
        // never covers the game picture. Its width is that column's width.
        root.post(new Runnable() {
            @Override
            public void run() {
                float bx = controls.blackX();
                int px = (int) (bx - 24f);
                if (px < 48) {
                    px = 48;
                }
                FrameLayout.LayoutParams p =
                        (FrameLayout.LayoutParams) bar.getLayoutParams();
                p.width = px;
                bar.setLayoutParams(p);
                Log.i(TAG, "top bar width " + px + " (blackX=" + bx + ")");
            }
        });
    }

    private Button smallButton(String text) {
        Button b = new Button(this, null, android.R.attr.buttonBarButtonStyle);
        b.setText(text);
        b.setTextSize(13f);
        b.setMinHeight(0);
        b.setMinimumHeight(0);
        b.setMinWidth(0);
        b.setMinimumWidth(0);
        int p = (int) (getResources().getDisplayMetrics().density * 6);
        b.setPadding(p, p / 2, p, p / 2);
        b.setBackgroundColor(0x88000000);
        b.setTextColor(Color.WHITE);
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        int gap = (int) (getResources().getDisplayMetrics().density * 6);
        lp.topMargin = gap;
        b.setLayoutParams(lp);
        return b;
    }

    /** "一念神魔" toggles the persisted damage/lifesteal bonus. */
    private Button buildShenmoButton() {
        toggleShenmo = smallButton("");
        toggleShenmo.setTextSize(12f);
        applyShenmoButtonState();
        toggleShenmo.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                shenmoEnabled = !shenmoEnabled;
                SharedPreferences prefs = getSharedPreferences(PREFS_NAME, MODE_PRIVATE);
                prefs.edit().putBoolean(PREF_SHENMO, shenmoEnabled).apply();
                applyShenmoButtonState();
                applyShenmoState();
                Toast.makeText(MainActivity.this,
                        shenmoEnabled
                                ? "一念神魔已开启：伤害加成 1000%，吸血 100%"
                                : "一念神魔已关闭",
                        Toast.LENGTH_SHORT).show();
            }
        });
        return toggleShenmo;
    }

    private void applyShenmoButtonState() {
        if (toggleShenmo == null) {
            return;
        }
        toggleShenmo.setText(shenmoEnabled ? "一念神魔·开" : "一念神魔·关");
        toggleShenmo.setAlpha(shenmoEnabled ? 1f : 0.4f);
    }

    private void applyShenmoState() {
        if (webView == null) {
            return;
        }
        final String js = "window.zmxyShenmo && window.zmxyShenmo("
                + (shenmoEnabled ? "true" : "false") + ")";
        mainHandler.post(new Runnable() {
            @Override
            public void run() {
                try {
                    webView.evaluateJavascript(js, null);
                } catch (Exception e) {
                    Log.w(TAG, "applyShenmoState failed: " + e);
                }
            }
        });
    }

    /** "编辑" toggles the layout editor: buttons become draggable. */
    private Button buildEditButton() {
        toggleEdit = smallButton("编辑");
        toggleEdit.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                boolean next = !controls.isEditMode();
                controls.setEditMode(next);
                toggleEdit.setText(next ? "完成" : "编辑");
                toggleEdit.setAlpha(next ? 1f : 0.4f);
                editPanel.setVisibility(next ? View.VISIBLE : View.GONE);
                Log.i(TAG, "edit mode=" + next);
                Toast.makeText(MainActivity.this,
                        next ? "编辑模式：拖动按钮调整位置，滑杆调整大小"
                                : "已退出编辑模式",
                        Toast.LENGTH_SHORT).show();
            }
        });
        toggleEdit.setAlpha(0.4f);
        return toggleEdit;
    }

    /** Size slider plus save / reset. Only shown while editing. */
    private LinearLayout buildEditPanel() {
        editPanel = new LinearLayout(this);
        editPanel.setOrientation(LinearLayout.VERTICAL);
        editPanel.setVisibility(View.GONE);

        sizeSeek = new android.widget.SeekBar(this);
        sizeSeek.setMax(100);
        sizeSeek.setProgress(controls.getSizeProgress());
        sizeSeek.setOnSeekBarChangeListener(new android.widget.SeekBar.OnSeekBarChangeListener() {
            @Override
            public void onProgressChanged(android.widget.SeekBar s, int p, boolean fromUser) {
                controls.setSizeProgress(p);
            }

            @Override
            public void onStartTrackingTouch(android.widget.SeekBar s) {
            }

            @Override
            public void onStopTrackingTouch(android.widget.SeekBar s) {
                controls.saveLayout();
            }
        });
        editPanel.addView(sizeSeek);

        Button save = smallButton("保存");
        save.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                controls.saveLayout();
                Toast.makeText(MainActivity.this, "键位已保存", Toast.LENGTH_SHORT).show();
            }
        });
        Button reset = smallButton("重置");
        reset.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                controls.resetLayout();
                sizeSeek.setProgress(controls.getSizeProgress());
                Toast.makeText(MainActivity.this, "已恢复默认布局", Toast.LENGTH_SHORT).show();
            }
        });
        editPanel.addView(save);
        editPanel.addView(reset);
        return editPanel;
    }

    // ------------------------------------------------------------------

    private void setupImmersive() {
        getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            // Use the whole panel, including the display-cutout region.
            getWindow().getAttributes().layoutInDisplayCutoutMode =
                    WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES;
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            getWindow().setDecorFitsSystemWindows(false);
            WindowInsetsController c = getWindow().getInsetsController();
            if (c != null) {
                c.hide(WindowInsets.Type.systemBars());
                c.setSystemBarsBehavior(
                        WindowInsetsController.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE);
            }
        } else {
            getWindow().getDecorView().setSystemUiVisibility(
                    View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY
                            | View.SYSTEM_UI_FLAG_FULLSCREEN
                            | View.SYSTEM_UI_FLAG_HIDE_NAVIGATION
                            | View.SYSTEM_UI_FLAG_LAYOUT_STABLE
                            | View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN
                            | View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION);
        }
    }

    /** Ask the panel for its highest mode so 120 Hz panels are not capped at 60. */
    private void setupHighRefreshRate() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) {
            return;
        }
        try {
            WindowManager wm = (WindowManager) getSystemService(Context.WINDOW_SERVICE);
            if (wm == null) {
                return;
            }
            Display display = wm.getDefaultDisplay();
            Display.Mode[] modes = display.getSupportedModes();
            if (modes == null || modes.length == 0) {
                return;
            }
            Display.Mode best = modes[0];
            for (Display.Mode m : modes) {
                if (m.getRefreshRate() > best.getRefreshRate()) {
                    best = m;
                }
            }
            WindowManager.LayoutParams lp = getWindow().getAttributes();
            lp.preferredDisplayModeId = best.getModeId();
            getWindow().setAttributes(lp);
            Log.i(TAG, "display mode " + best.getModeId() + " @ "
                    + best.getRefreshRate() + " Hz");
        } catch (Exception e) {
            Log.w(TAG, "refresh rate setup failed: " + e);
        }
    }

    // ------------------------------------------------------------------

    @Override
    public boolean dispatchKeyEvent(KeyEvent event) {
        int action = event.getAction();
        // Android's BACK button is the phone's only "Esc": it toggles the game's
        // pause menu, exactly like the Esc key would on a keyboard.
        if (event.getKeyCode() == KeyEvent.KEYCODE_BACK) {
            if (action == KeyEvent.ACTION_DOWN) {
                sendKey(KeyMap.MENU, true);
                sendKey(KeyMap.MENU, false);
                Log.i(TAG, "back -> Esc");
            }
            return true;
        }
        if (action == KeyEvent.ACTION_DOWN || action == KeyEvent.ACTION_UP) {
            boolean down = action == KeyEvent.ACTION_DOWN;
            int src = event.getSource();
            boolean pad = (src & InputDevice.SOURCE_GAMEPAD) != 0
                    || (src & InputDevice.SOURCE_JOYSTICK) != 0;
            if (pad && gamepad != null && gamepad.onKeyEvent(event)) {
                return true;
            }
            // Hardware keyboards, `adb shell input keyevent` (source 0, device "Virtual")
            // and any other non-gamepad source go to player 1.
            KeyMap.Key k = GamepadBridge.mapKeyboardKey(0, event.getKeyCode());
            if (k != null) {
                sendKey(k, down);
                return true;
            }
        }
        return super.dispatchKeyEvent(event);
    }

    @Override
    public boolean dispatchGenericMotionEvent(MotionEvent event) {
        if (gamepad != null && gamepad.onMotionEvent(event)) {
            return true;
        }
        return super.dispatchGenericMotionEvent(event);
    }

    @Override
    public void onWindowFocusChanged(boolean hasFocus) {
        super.onWindowFocusChanged(hasFocus);
        if (hasFocus) {
            setupImmersive();
            scanGamepads();
        }
    }

    private void scanGamepads() {
        if (gamepad == null) {
            return;
        }
        int[] ids = InputDevice.getDeviceIds();
        for (int id : ids) {
            gamepad.onInputDeviceAdded(id);
        }
        Log.i(TAG, "gamepads: " + gamepad.playerCount());
    }

    // ------------------------------------------------------------------

    private void sendKey(final KeyMap.Key key, final boolean down) {
        if (webView == null) {
            return;
        }
        final String js = "zmxyKey(" + jsString(down ? "keydown" : "keyup") + ","
                + jsString(key.key) + "," + jsString(key.code) + "," + key.location + ")";
        Log.i(TAG, "sendKey " + key.label + " down=" + down + " js=" + js);
        mainHandler.post(new Runnable() {
            @Override
            public void run() {
                try {
                    webView.evaluateJavascript(js, null);
                } catch (Exception e) {
                    Log.w(TAG, "evaluateJavascript failed: " + e);
                }
            }
        });
    }

    private static String jsString(String v) {
        StringBuilder sb = new StringBuilder(v.length() + 2);
        sb.append('"');
        for (int i = 0; i < v.length(); i++) {
            char c = v.charAt(i);
            switch (c) {
                case '"':
                    sb.append("\\\"");
                    break;
                case '\\':
                    sb.append("\\\\");
                    break;
                case '\n':
                    sb.append("\\n");
                    break;
                case '\r':
                    sb.append("\\r");
                    break;
                default:
                    if (c < 0x20) {
                        sb.append(String.format(Locale.US, "\\u%04x", (int) c));
                    } else {
                        sb.append(c);
                    }
            }
        }
        sb.append('"');
        return sb.toString();
    }

    // ------------------------------------------------------------------

    @Override
    protected void onPause() {
        super.onPause();
        if (gamepad != null) {
            gamepad.releaseAll();
        }
        if (controls != null) {
            controls.releaseAllKeys();
        }
        if (webView != null) {
            webView.onPause();
        }
    }

    @Override
    protected void onResume() {
        super.onResume();
        if (webView != null) {
            webView.onResume();
        }
        scanGamepads();
    }

    @Override
    protected void onDestroy() {
        if (webView != null) {
            webView.stopLoading();
            webView.loadUrl("about:blank");
        }
        if (startedServer != null) {
            startedServer.stop();
        }
        super.onDestroy();
    }

    @Override
    public void onBackPressed() {
        // BACK is consumed in dispatchKeyEvent() and mapped to the game's Esc,
        // so reaching here means the game did not want it: leave the app.
        super.onBackPressed();
    }
}
