package classes;

 import java.sql.Date;
public class Showtime {
private int showtime;
private Date Starttime;
Movie movie;
private int hall;
private int availableseats;
 public Showtime(int showtime, Date starttime, Movie movie, int hall, int availableseats) {
	super();
	this.showtime = showtime;
	Starttime = starttime;
	this.movie = movie;
	this.hall = hall;
	this.availableseats = availableseats;
}
public int getShowtime() {
	return showtime;
}
public void setShowtime(int showtime) {
	this.showtime = showtime;
}
public Date getStarttime() {
	return Starttime;
}
public void setStarttime(Date starttime) {
	Starttime = starttime;
}
public Movie getMovie() {
	return movie;
}
public void setMovie(Movie movie) {
	this.movie = movie;
}
public int getHall() {
	return hall;
}
public void setHall(int hall) {
	this.hall = hall;
}
public int getAvailableseats() {
	return availableseats;
}
public void setAvailableseats(int availableseats) {
	this.availableseats = availableseats;
}


}
