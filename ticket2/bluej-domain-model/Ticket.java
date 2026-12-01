import java.time.LocalDateTime;

public class Ticket {
    public Long id;
    public BookingSeat bookingSeat;
    public String ticketCode;
    // status: VALID | USED | CANCELLED
    public String status = "VALID";
    public LocalDateTime issuedAt = LocalDateTime.now();
    public LocalDateTime usedAt;

    public void checkIn() {
        if ("VALID".equals(status)) {
            status = "USED";
            usedAt = LocalDateTime.now();
        }
    }
}
