package com.zmxy2.offline;

import android.content.res.AssetManager;
import android.util.Log;

import java.io.BufferedInputStream;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.InetAddress;
import java.net.ServerSocket;
import java.net.Socket;
import java.net.URLDecoder;
import java.util.HashMap;
import java.util.Locale;
import java.util.Map;

/**
 * Tiny loopback HTTP server that streams the APK assets to the WebView.
 *
 * Ruffle needs {@code Content-Type: application/wasm} for the streaming
 * instantiation path, and the game loads its companion SWFs (including the level packages) through
 * relative URLs, so everything is served over a single origin.
 */
public final class AssetServer {

    private static final String TAG = "AssetServer";

    private static final Map<String, String> MIME = new HashMap<String, String>();

    static {
        MIME.put("html", "text/html; charset=utf-8");
        MIME.put("htm", "text/html; charset=utf-8");
        MIME.put("js", "application/javascript; charset=utf-8");
        MIME.put("mjs", "application/javascript; charset=utf-8");
        MIME.put("wasm", "application/wasm");
        MIME.put("swf", "application/x-shockwave-flash");
        MIME.put("json", "application/json; charset=utf-8");
        MIME.put("css", "text/css; charset=utf-8");
        MIME.put("png", "image/png");
        MIME.put("jpg", "image/jpeg");
        MIME.put("svg", "image/svg+xml");
        MIME.put("txt", "text/plain; charset=utf-8");
    }

    private final AssetManager assets;
    private ServerSocket serverSocket;

    /** Kept stable across launches so the WebView origin (and its localStorage) is stable. */
    private static final int PREFERRED_PORT = 46124;
    private Thread acceptThread;
    private volatile int port = -1;

    public AssetServer(AssetManager assets) {
        this.assets = assets;
    }

    public int start() throws IOException {
        // A fixed port matters: Ruffle's SharedObject (save game) is persisted in the
        // browser's localStorage, which is scoped to the origin (scheme+host+port).
        // An ephemeral port would give every launch a fresh, empty localStorage and
        // silently drop the save. Fall back to an ephemeral port only if it is taken.
        // ZMXY2 uses a dedicated fixed port (46124) so its saves never collide
        // with ZMXY1 (46123).  Do NOT silently fall back to an ephemeral port:
        // that would change the WebView origin and make existing saves disappear.
        serverSocket = new ServerSocket();
        serverSocket.setReuseAddress(true);
        serverSocket.bind(new java.net.InetSocketAddress(
                InetAddress.getByName("127.0.0.1"), PREFERRED_PORT), 25);
        port = PREFERRED_PORT;
        acceptThread = new Thread(new Runnable() {
            @Override
            public void run() {
                acceptLoop();
            }
        }, "zmxy2-asset-server");
        acceptThread.start();
        Log.i(TAG, "serving assets on http://127.0.0.1:" + port + "/");
        return port;
    }

    public int port() {
        return port;
    }

    public void stop() {
        try {
            if (serverSocket != null) {
                serverSocket.close();
            }
        } catch (IOException ignored) {
        }
    }

    private void acceptLoop() {
        while (!serverSocket.isClosed()) {
            try {
                final Socket socket = serverSocket.accept();
                Thread t = new Thread(new Runnable() {
                    @Override
                    public void run() {
                        handle(socket);
                    }
                }, "zmxy2-http");
                t.setDaemon(true);
                t.start();
            } catch (IOException e) {
                if (!serverSocket.isClosed()) {
                    Log.w(TAG, "accept failed: " + e);
                }
                return;
            }
        }
    }

    private void handle(Socket socket) {
        try {
            socket.setSoTimeout(15000);
            InputStream in = new BufferedInputStream(socket.getInputStream(), 16384);
            OutputStream out = socket.getOutputStream();

            String requestLine = readLine(in);
            if (requestLine == null) {
                return;
            }
            String path = requestLine;
            String method = "GET";
            int sp = requestLine.indexOf(' ');
            if (sp >= 0) {
                method = requestLine.substring(0, sp);
                path = requestLine.substring(sp + 1);
            }
            int sp2 = path.indexOf(' ');
            if (sp2 >= 0) {
                path = path.substring(0, sp2);
            }

            // Drain headers.
            String line;
            int contentLength = 0;
            while ((line = readLine(in)) != null && !line.isEmpty()) {
                String lower = line.toLowerCase(Locale.US);
                if (lower.startsWith("content-length:")) {
                    try {
                        contentLength = Integer.parseInt(line.substring(15).trim());
                    } catch (NumberFormatException ignored) {
                    }
                }
            }
            if (contentLength > 0) {
                byte[] junk = new byte[contentLength];
                int read = 0;
                while (read < contentLength) {
                    int n = in.read(junk, read, contentLength - read);
                    if (n < 0) {
                        break;
                    }
                    read += n;
                }
            }

            if (!"GET".equals(method) && !"HEAD".equals(method)) {
                writeResponse(out, 405, "Method Not Allowed", "text/plain; charset=utf-8",
                        "method not allowed".getBytes("UTF-8"), false);
                return;
            }

            String decoded;
            try {
                decoded = URLDecoder.decode(path, "UTF-8");
            } catch (Exception e) {
                decoded = path;
            }
            if (decoded.isEmpty() || "/".equals(decoded)) {
                decoded = "/player.html";
            }
            String assetPath = decoded.startsWith("/") ? decoded.substring(1) : decoded;

            byte[] body = readAsset(assetPath);
            if (body == null) {
                byte[] msg = ("not found: " + assetPath).getBytes("UTF-8");
                writeResponse(out, 404, "Not Found", "text/plain; charset=utf-8", msg,
                        "HEAD".equals(method));
                return;
            }

            String type = mimeType(assetPath);
            writeResponse(out, 200, "OK", type, body, "HEAD".equals(method));
        } catch (IOException e) {
            Log.w(TAG, "request failed: " + e);
        } finally {
            try {
                socket.close();
            } catch (IOException ignored) {
            }
        }
    }

    private static byte[] readAsset(String path) {
        InputStream in = null;
        try {
            in = openAsset(path);
            if (in == null) {
                return null;
            }
            ByteArrayOutputStream bos = new ByteArrayOutputStream(64 * 1024);
            byte[] buf = new byte[64 * 1024];
            int n;
            while ((n = in.read(buf)) > 0) {
                bos.write(buf, 0, n);
            }
            return bos.toByteArray();
        } catch (IOException e) {
            Log.w(TAG, "asset read failed: " + path + " " + e);
            return null;
        } finally {
            if (in != null) {
                try {
                    in.close();
                } catch (IOException ignored) {
                }
            }
        }
    }

    private static InputStream openAsset(String path) throws IOException {
        // Assets are stored flattened under assets/, so nested folders keep
        // their relative structure: "game/main.swf", "ruffle/ruffle.js".
        try {
            InputStream in = assetsRef.open(path);
            if (in != null) {
                return in;
            }
        } catch (IOException ignored) {
        }
        // Some devices expose assets through the root as well.
        try {
            InputStream in2 = assetsRef.open("assets/" + path);
            if (in2 != null) {
                return in2;
            }
        } catch (IOException ignored) {
        }
        StringBuilder sb = new StringBuilder();
        try {
            String[] root = assetsRef.list("");
            if (root != null) {
                for (String s : root) {
                    sb.append(s).append(' ');
                }
            }
        } catch (IOException ignored) {
        }
        Log.w(TAG, "asset missing: '" + path + "' ; visible root entries: [" + sb + "]");
        return null;
    }

    private static AssetManager assetsRef;

    public static void bindAssets(AssetManager am) {
        assetsRef = am;
    }

    private static String readLine(InputStream in) throws IOException {
        StringBuilder sb = new StringBuilder(64);
        int c;
        while ((c = in.read()) >= 0) {
            if (c == '\n') {
                break;
            }
            if (c != '\r') {
                sb.append((char) c);
            }
            if (sb.length() > 16384) {
                break;
            }
        }
        if (c < 0 && sb.length() == 0) {
            return null;
        }
        return sb.toString();
    }

    private static String mimeType(String path) {
        int dot = path.lastIndexOf('.');
        String ext = dot >= 0 ? path.substring(dot + 1).toLowerCase(Locale.US) : "";
        String type = MIME.get(ext);
        return type != null ? type : "application/octet-stream";
    }

    private static void writeResponse(OutputStream out, int code, String reason,
                                      String contentType, byte[] body, boolean headOnly)
            throws IOException {
        StringBuilder h = new StringBuilder(256);
        h.append("HTTP/1.1 ").append(code).append(' ').append(reason).append("\r\n");
        h.append("Content-Type: ").append(contentType).append("\r\n");
        h.append("Content-Length: ").append(body.length).append("\r\n");
        h.append("Cache-Control: no-cache\r\n");
        h.append("Connection: close\r\n");
        h.append("\r\n");
        out.write(h.toString().getBytes("UTF-8"));
        if (!headOnly) {
            out.write(body);
        }
        out.flush();
    }
}
