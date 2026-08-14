package classes;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Time;
import java.time.LocalTime;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;

public class ReservationDAO {
    private final Connection conn;

    public ReservationDAO(Connection conn) {
        this.conn = conn;
    }

    public boolean isReserved(String movie, int screen, String seat, String showDate, String showTime) {
        try {
            String sql = "SELECT 1 FROM reservations WHERE movie = ? AND screen = ? AND seat = ? AND show_date = ? AND show_time = ?";
            PreparedStatement stmt = conn.prepareStatement(sql);
            stmt.setString(1, movie);
            stmt.setInt(2, screen);
            stmt.setString(3, seat);
            stmt.setDate(4, java.sql.Date.valueOf(showDate));
            stmt.setTime(5, parseSqlTime(showTime));

            ResultSet rs = stmt.executeQuery();
            return rs.next();
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public static Time parseSqlTime(String showTime) {
        if (showTime == null || showTime.isBlank()) {
            throw new IllegalArgumentException("Show time is missing.");
        }
        String trimmed = showTime.trim();
        if (trimmed.contains(".")) {
            trimmed = trimmed.substring(0, trimmed.indexOf('.'));
        }
        if (trimmed.length() == 5) {
            trimmed = trimmed + ":00";
        }
        try {
            return Time.valueOf(LocalTime.parse(trimmed, DateTimeFormatter.ofPattern("H:mm:ss")));
        } catch (DateTimeParseException ex) {
            return Time.valueOf(LocalTime.parse(trimmed, DateTimeFormatter.ofPattern("H:mm")));
        }
    }
}
