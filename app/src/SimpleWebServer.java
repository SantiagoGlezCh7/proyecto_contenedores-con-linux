package app.src;

import com.sun.net.httpserver.HttpExchange;
import com.sun.net.httpserver.HttpHandler;
import com.sun.net.httpserver.HttpServer;

import java.io.File;
import java.io.IOException;
import java.io.OutputStream;
import java.net.InetSocketAddress;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;

/**
 * Servidor Web Simple en Java
 * -----------------------------------------------------------------------------
 * Autor: DevOps Junior (Jules)
 * Descripción: Un servidor HTTP básico utilizando solo la librería estándar
 *              para servir archivos estáticos y datos JSON.
 * -----------------------------------------------------------------------------
 */
public class SimpleWebServer {

    private static final int PORT = 8000;
    private static final String STATIC_DIR = "app/static";
    private static final String DATA_DIR = "data";

    public static void main(String[] args) throws IOException {
        HttpServer server = HttpServer.create(new InetSocketAddress(PORT), 0);

        // Contexto para servir la aplicación web (index.html, css, js)
        server.createContext("/", new StaticFileHandler(STATIC_DIR));

        // Contexto para servir los datos generados por el pipeline (stats.json)
        server.createContext("/api/data", new DataFileHandler(DATA_DIR));

        server.setExecutor(null); // crea un ejecutor por defecto
        System.out.println("[INFO] Servidor iniciado en el puerto " + PORT);
        server.start();
    }

    static class StaticFileHandler implements HttpHandler {
        private final String baseDir;

        public StaticFileHandler(String baseDir) {
            this.baseDir = baseDir;
        }

        @Override
        public void handle(HttpExchange t) throws IOException {
            String uriPath = t.getRequestURI().getPath();

            // Redirigir raíz a index.html
            if (uriPath.equals("/")) {
                uriPath = "/index.html";
            }

            // Seguridad básica: evitar salir del directorio (../)
            if (uriPath.contains("..")) {
                sendResponse(t, 403, "Forbidden");
                return;
            }

            Path filePath = Paths.get(baseDir + uriPath);
            File file = filePath.toFile();

            if (file.exists() && !file.isDirectory()) {
                byte[] response = Files.readAllBytes(filePath);
                t.sendResponseHeaders(200, response.length);
                OutputStream os = t.getResponseBody();
                os.write(response);
                os.close();
            } else {
                sendResponse(t, 404, "404 Not Found: " + uriPath);
            }
        }
    }

    static class DataFileHandler implements HttpHandler {
        private final String dataDir;

        public DataFileHandler(String dataDir) {
            this.dataDir = dataDir;
        }

        @Override
        public void handle(HttpExchange t) throws IOException {
            // Servir stats.json
            Path filePath = Paths.get(dataDir + "/stats.json");
            File file = filePath.toFile();

            if (file.exists()) {
                byte[] response = Files.readAllBytes(filePath);
                t.getResponseHeaders().set("Content-Type", "application/json");
                t.sendResponseHeaders(200, response.length);
                OutputStream os = t.getResponseBody();
                os.write(response);
                os.close();
            } else {
                sendResponse(t, 404, "Data not found. Run pipeline first.");
            }
        }
    }

    private static void sendResponse(HttpExchange t, int statusCode, String response) throws IOException {
        t.sendResponseHeaders(statusCode, response.length());
        OutputStream os = t.getResponseBody();
        os.write(response.getBytes());
        os.close();
    }
}
