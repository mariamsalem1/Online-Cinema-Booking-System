# Vintage Cinema — Online Booking

Jakarta Servlet/JSP web app for reserving cinema seats, adding concessions, and managing films from an admin dashboard.

## Requirements

- **JDK 22** (Eclipse JavaSE-22)
- **Eclipse IDE for Enterprise Java** (WTP)
- **Apache Tomcat 10+** (Jakarta Servlet 5)
- **MySQL 8** with a database named `cinema_project`

### Libraries (add in Eclipse)

The project is not Maven-based. Add these JARs to the build path and `WEB-INF/lib` (or Deployment Assembly):

- MySQL Connector/J (`mysql-connector-j`)
- Jakarta Servlet API 5 (provided by Tomcat if you target the server runtime)
- Jakarta Mail 2.x and Jakarta Activation (only needed for confirmation emails)

If Eclipse still lists JARs under `C:/Users/farou/Downloads/...`, remove those entries and point to copies on this computer.

## Database

Create the schema once:

```sql
CREATE DATABASE cinema_project;
```

Default connection (see `src/main/java/classes/DBConnection.java`):

| Setting  | Value            |
|----------|------------------|
| Host     | `localhost:3306` |
| Database | `cinema_project` |
| User     | `root`           |
| Password | `100100`         |

On first deploy, `SchemaInitListener` creates tables, snack bundles, screens 1–3, and a default admin. You can also run `classes.JDBCCINEMA` as a Java application to set up the schema without starting Tomcat.

## Run in Eclipse

1. Import the folder as an **Existing Eclipse Project** (or Dynamic Web Project named `CinemaBooking`).
2. Set the **Targeted Runtime** to Tomcat 10+.
3. Add the JARs listed above.
4. Start MySQL, then **Run on Server**.
5. Open [http://localhost:8080/CinemaBooking/](http://localhost:8080/CinemaBooking/).

## Accounts

| Role     | Username | Password | Notes                                      |
|----------|----------|----------|--------------------------------------------|
| Admin    | `admin`  | `admin`  | Created automatically on first startup     |
| Customer | (yours)  | (yours)  | Sign up on the site; starts with **500 EGP** |

Tickets are **50 EGP** per seat. Snacks are charged from the same balance.

## Booking flow

1. Landing page → **Sign in** (Customer or Admin).
2. **Now Showing** → showtimes → seats (rows A–E, 8 across).
3. Optional concessions → confirmation receipt.
4. **History** lists tickets and snacks for the signed-in customer.
5. Admins add films and showtimes, delete titles/users, and clear reserved seats.

## Project layout

```
src/main/java/classes/     Servlets, DAOs, schema helper
src/main/webapp/           JSP pages, css/cinema.css, includes/
src/main/webapp/WEB-INF/   web.xml (welcome file: index.jsp)
```

Email sending uses `GmailSender`. A mail failure does not stop a booking; it is logged and the receipt still shows.

## License

Student coursework project. Not for production use (passwords are stored in plain text).
