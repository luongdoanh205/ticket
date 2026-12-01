import java.util.ArrayList;
import java.util.List;

public class Room {
    public Long id;
    public String name;
    public String roomType;
    // status: ACTIVE | INACTIVE
    public String status = "ACTIVE";
    public Cinema cinema;
    public List<Seat> seats = new ArrayList<>();
    public List<Showtime> showtimes = new ArrayList<>();
}
