import java.math.BigDecimal;
import java.time.LocalDateTime;

public class Payment {
    public Long id;
    public Booking booking;
    public String method;
    public BigDecimal amount;
    // status: PENDING | SUCCESS | FAILED
    public String status = "PENDING";
    public String transactionRef;
    public LocalDateTime paidAt;

    public void markSuccessful() {
        status = "SUCCESS";
        paidAt = LocalDateTime.now();
    }

    public void markFailed() { status = "FAILED"; }
}
