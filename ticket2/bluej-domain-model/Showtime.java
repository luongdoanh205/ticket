import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

public class Showtime {
    public Long id;
    public Movie movie;
    public Room room;
    public LocalDateTime startAt;
    public LocalDateTime endAt;
    public BigDecimal basePrice;
    // status: AVAILABLE | FULL | CANCELLED
    public String status = "AVAILABLE";
    public List<Booking> bookings = new ArrayList<>();

    public boolean isBookable(LocalDateTime now) {
        return !"CANCELLED".equals(status) && startAt != null && startAt.isAfter(now)
                && endAt != null && endAt.isAfter(startAt);
    }
}
