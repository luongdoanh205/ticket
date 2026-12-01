import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.Objects;

public class Booking {
    public Long id;
    // Online booking has a customer; a counter sale can instead be attributed to soldBy.
    public User user;
    public User soldBy;
    public String customerName;
    public String customerEmail;
    public String customerPhone;
    public Showtime showtime;
    // status: PENDING | PAID | CANCELLED | EXPIRED
    public String status = "PENDING";
    public BigDecimal totalAmount;
    public LocalDateTime holdExpiresAt;
    public List<BookingSeat> seats = new ArrayList<>();
    public List<Payment> payments = new ArrayList<>();

    public BigDecimal calculateTotal() {
        return seats.stream().map(seat -> seat.unitPrice).filter(Objects::nonNull)
                .reduce(BigDecimal.ZERO, BigDecimal::add);
    }

    public void cancel() {
        status = "CANCELLED";
        seats.forEach(BookingSeat::release);
    }

    public void expire() {
        status = "EXPIRED";
        seats.forEach(BookingSeat::release);
    }
}
