package ma.emsi;

import com.sun.net.httpserver.HttpExchange;
import com.sun.net.httpserver.HttpServer;
import java.io.IOException;
import java.net.InetSocketAddress;
import java.nio.charset.StandardCharsets;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.concurrent.Executors;

public class App {
    public static void main(String[] args) throws IOException {
        HttpServer server = HttpServer.create(new InetSocketAddress(8080), 0);
        server.setExecutor(Executors.newFixedThreadPool(4));
        server.createContext("/api/status", App::status);
        server.start();
    }

    private static void status(HttpExchange exchange) throws IOException {
        try (exchange) {
            if (!exchange.getRequestURI().getPath().equals("/api/status")) {
                reply(exchange, 404, "{\"error\":\"not_found\"}");
                return;
            }
            if (!exchange.getRequestMethod().equals("GET")) {
                exchange.getResponseHeaders().set("Allow", "GET");
                reply(exchange, 405, "{\"error\":\"method_not_allowed\"}");
                return;
            }
            String version = System.getenv().getOrDefault("APP_VERSION", "local");
            if (!version.matches("[a-zA-Z0-9_.-]{1,128}")) {
                version = "unknown";
            }
            int code = databaseIsReady() ? 200 : 503;
            String state = code == 200 ? "connected" : "unavailable";
            reply(exchange, code, "{\"backend\":\"running\",\"database\":\""
                    + state + "\",\"version\":\"" + version + "\"}");
        }
    }

    private static boolean databaseIsReady() {
        String url = System.getenv("DATABASE_URL");
        if (url == null) {
            return false;
        }
        try (var connection = DriverManager.getConnection(url, System.getenv("DB_USER"),
                     System.getenv("DB_PASSWORD"));
             var statement = connection.createStatement()) {
            statement.setQueryTimeout(3);
            try (var result = statement.executeQuery("SELECT 1")) {
                return result.next() && result.getInt(1) == 1;
            }
        } catch (SQLException ex) {
            System.err.println("PostgreSQL indisponible (SQLState " + ex.getSQLState() + ")");
            return false;
        }
    }

    private static void reply(HttpExchange exchange, int code, String json) throws IOException {
        byte[] body = json.getBytes(StandardCharsets.UTF_8);
        exchange.getResponseHeaders().set("Content-Type", "application/json; charset=utf-8");
        exchange.getResponseHeaders().set("Cache-Control", "no-store");
        exchange.sendResponseHeaders(code, body.length);
        exchange.getResponseBody().write(body);
    }
}
