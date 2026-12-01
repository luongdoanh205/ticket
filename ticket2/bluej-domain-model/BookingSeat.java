import java.math.BigDecimal;
import java.time.LocalDateTime;

// Association entity: records which seat was held/sold for a particular showtime.
public class BookingSeat {
    public Long id;
    public Booking booking;
    public Showtime showtime;
    public Seat seat;
    public BigDecimal unitPrice;
    // holdStatus: HELD | RELEASED | SOLD
    public String holdStatus = "HELD";
    public LocalDateTime holdExpiresAt;
    public Ticket ticket;

    public void release() { holdStatus = "RELEASED"; }
    public void markSold() { holdStatus = "SOLD"; }
}
