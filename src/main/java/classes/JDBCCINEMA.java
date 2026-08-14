package classes;

import java.sql.Connection;
import java.sql.SQLException;
import java.sql.Statement;

public class JDBCCINEMA {

    public static void main(String[] args) {
        try (Connection conn = DBConnection.getConnection()) {
            System.out.println("Connected to MySQL database: cinema_project");
            createTables(conn);
            System.out.println("Schema ready.");
        } catch (Exception e) {
            System.out.println("SQL error.");
            e.printStackTrace();
        }
    }

    public static void createTables(Connection conn) throws SQLException {
        Statement stmt = conn.createStatement();

        stmt.executeUpdate("CREATE TABLE IF NOT EXISTS Users (" +
                "userID INT AUTO_INCREMENT PRIMARY KEY, " +
                "name VARCHAR(100) NOT NULL, " +
                "email VARCHAR(100) UNIQUE NOT NULL, " +
                "password VARCHAR(100) NOT NULL, " +
                "isAdmin BOOLEAN DEFAULT FALSE, " +
                "balance DOUBLE DEFAULT 500)");

        addColumnIfMissing(stmt, "ALTER TABLE Users ADD COLUMN balance DOUBLE DEFAULT 500");

        stmt.executeUpdate("CREATE TABLE IF NOT EXISTS Movies (" +
                "movieID INT AUTO_INCREMENT PRIMARY KEY, " +
                "title VARCHAR(200) NOT NULL, " +
                "description TEXT, " +
                "genre VARCHAR(100), " +
                "duration INT, " +
                "rating DOUBLE, " +
                "trailerURL VARCHAR(500))");

        stmt.executeUpdate("CREATE TABLE IF NOT EXISTS Screens (" +
                "screenID INT AUTO_INCREMENT PRIMARY KEY, " +
                "name VARCHAR(100) NOT NULL, " +
                "totalSeats INT NOT NULL)");

        stmt.executeUpdate("CREATE TABLE IF NOT EXISTS Showtimes (" +
                "showtimeID INT AUTO_INCREMENT PRIMARY KEY, " +
                "startTime DATETIME NOT NULL, " +
                "showDate DATE NOT NULL, " +
                "movieID INT NOT NULL, " +
                "screenID INT NOT NULL, " +
                "FOREIGN KEY (movieID) REFERENCES Movies(movieID), " +
                "FOREIGN KEY (screenID) REFERENCES Screens(screenID))");

        stmt.executeUpdate("CREATE TABLE IF NOT EXISTS Seats (" +
                "seatID INT AUTO_INCREMENT PRIMARY KEY, " +
                "screenID INT NOT NULL, " +
                "rowNum INT NOT NULL, " +
                "seatNumber INT NOT NULL, " +
                "isAvailable BOOLEAN DEFAULT TRUE, " +
                "FOREIGN KEY (screenID) REFERENCES Screens(screenID))");

        stmt.executeUpdate("CREATE TABLE IF NOT EXISTS Bookings (" +
                "bookingID INT AUTO_INCREMENT PRIMARY KEY, " +
                "userID INT NOT NULL, " +
                "showtimeID INT NOT NULL, " +
                "bookingTime DATETIME DEFAULT CURRENT_TIMESTAMP, " +
                "totalPrice DOUBLE NOT NULL, " +
                "FOREIGN KEY (userID) REFERENCES Users(userID), " +
                "FOREIGN KEY (showtimeID) REFERENCES Showtimes(showtimeID))");

        stmt.executeUpdate("CREATE TABLE IF NOT EXISTS Booking_Seat (" +
                "bookingID INT, " +
                "seatID INT, " +
                "PRIMARY KEY (bookingID, seatID), " +
                "FOREIGN KEY (bookingID) REFERENCES Bookings(bookingID), " +
                "FOREIGN KEY (seatID) REFERENCES Seats(seatID))");

        stmt.executeUpdate("CREATE TABLE IF NOT EXISTS Payments (" +
                "paymentID INT AUTO_INCREMENT PRIMARY KEY, " +
                "bookingID INT NOT NULL, " +
                "paymentMethod VARCHAR(50), " +
                "paymentStatus VARCHAR(50), " +
                "amount DOUBLE NOT NULL, " +
                "FOREIGN KEY (bookingID) REFERENCES Bookings(bookingID))");

        stmt.executeUpdate("CREATE TABLE IF NOT EXISTS Admins (" +
                "id INT AUTO_INCREMENT PRIMARY KEY, " +
                "username VARCHAR(100) UNIQUE NOT NULL, " +
                "password VARCHAR(100) NOT NULL)");

        stmt.executeUpdate("CREATE TABLE IF NOT EXISTS reservations (" +
                "reservationID INT AUTO_INCREMENT PRIMARY KEY, " +
                "username VARCHAR(100), " +
                "movie VARCHAR(200) NOT NULL, " +
                "screen INT NOT NULL, " +
                "seat VARCHAR(10) NOT NULL, " +
                "show_date DATE NOT NULL, " +
                "show_time TIME NOT NULL, " +
                "UNIQUE KEY uniq_seat (movie, screen, seat, show_date, show_time))");

        addColumnIfMissing(stmt, "ALTER TABLE reservations ADD COLUMN username VARCHAR(100)");

        stmt.executeUpdate("CREATE TABLE IF NOT EXISTS Bundles (" +
                "bundleID INT AUTO_INCREMENT PRIMARY KEY, " +
                "name VARCHAR(100) NOT NULL UNIQUE, " +
                "price DOUBLE NOT NULL)");

        stmt.executeUpdate("CREATE TABLE IF NOT EXISTS BundleBookings (" +
                "id INT AUTO_INCREMENT PRIMARY KEY, " +
                "username VARCHAR(100), " +
                "movieTitle VARCHAR(200), " +
                "bundleName VARCHAR(100), " +
                "price DOUBLE, " +
                "bookingTime DATETIME DEFAULT CURRENT_TIMESTAMP)");

        stmt.executeUpdate("INSERT IGNORE INTO Screens (screenID, name, totalSeats) VALUES " +
                "(1, 'Screen 1', 40), (2, 'Screen 2', 40), (3, 'Screen 3', 40)");

        stmt.executeUpdate("INSERT IGNORE INTO Bundles (bundleID, name, price) VALUES " +
                "(1, 'Popcorn', 40), " +
                "(2, 'Soft Drink', 25), " +
                "(3, 'Nachos', 45), " +
                "(4, 'Combo Meal', 70)");

        stmt.executeUpdate("INSERT IGNORE INTO Admins (username, password) VALUES ('admin', 'admin')");

        stmt.close();
    }

    private static void addColumnIfMissing(Statement stmt, String alterSql) {
        try {
            stmt.executeUpdate(alterSql);
        } catch (SQLException ignored) {
            // Column already exists on an older database.
        }
    }
}
