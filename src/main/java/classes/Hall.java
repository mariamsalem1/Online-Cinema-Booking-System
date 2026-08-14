package classes;

public class Hall {
private int hallid;
private String name;
private int totalseats;
public Hall(int hallid, String name, int totalseats) {
	super();
	this.hallid = hallid;
	this.name = name;
	this.totalseats = totalseats;
}
public int getHallid() {
	return hallid;
}
public void setHallid(int hallid) {
	this.hallid = hallid;
}
public String getName() {
	return name;
}
public void setName(String name) {
	this.name = name;
}
public int getTotalseats() {
	return totalseats;
}
public void setTotalseats(int totalseats) {
	this.totalseats = totalseats;
}
//lesa fi getavaiableseats
}
