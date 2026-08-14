package classes;

import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;

import java.sql.Connection;

@WebListener
public class SchemaInitListener implements ServletContextListener {

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        try (Connection conn = DBConnection.getConnection()) {
            JDBCCINEMA.createTables(conn);
        } catch (Exception e) {
            sce.getServletContext().log("Could not initialize cinema schema", e);
        }
    }
}
