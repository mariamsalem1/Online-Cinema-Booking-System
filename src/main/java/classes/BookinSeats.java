package classes;

import java.sql.*;

public class BookinSeats{
	 // Database credentials
    static final String DB_URL = "jdbc:mysql://localhost:3306/cinema_project";
    static final String USER = "root";
    static final String PASSWORD = "100100"; // replace with your actual MySQL password

    private static final int MAX_SEATS_PER_USER = 5;

    public static String bookSeats(int userId, int showId, int seatsRequested) {
        String result = "";
        try (Connection con = DriverManager.getConnection(DB_URL, USER, PASSWORD)) {

            // Step 1: Check existing booked seats for this user and show
            String checkSql = "SELECT SUM(seats_booked) AS total FROM bookings WHERE user_id = ? AND show_id = ?";
            PreparedStatement checkStmt = con.prepareStatement(checkSql);
            checkStmt.setInt(1, userId);
            checkStmt.setInt(2, showId);
            ResultSet rs = checkStmt.executeQuery();

            int alreadyBooked = 0;
            if (rs.next()) {
                alreadyBooked = rs.getInt("total");
            }

            int remainingSeats = MAX_SEATS_PER_USER - alreadyBooked;

            // Step 2: Decide if booking is allowed
            if (seatsRequested <= remainingSeats) {
                String insertSql = "INSERT INTO bookings (user_id, show_id, seats_booked) VALUES (?, ?, ?)";
                PreparedStatement insertStmt = con.prepareStatement(insertSql);
                insertStmt.setInt(1, userId);
                insertStmt.setInt(2, showId);
                insertStmt.setInt(3, seatsRequested);

                int rows = insertStmt.executeUpdate();
                if (rows > 0) {
                    result = "Booking successful! You booked " + seatsRequested + " seat(s).";
                } else {
                    result = "Booking failed. Please try again.";
                }
            } else {
                result = "Booking limit exceeded. You can only book " + remainingSeats + " more seat(s).";
            }

        } catch (Exception e) {
            e.printStackTrace();
            result = "Error occurred during booking.";
        }

        return result;
    }


    public static void main(String[] args) {
        String result = bookSeats(1, 2, 2); // example: userId=1, showId=2, 2 seats
        System.out.println(result);
    }}
