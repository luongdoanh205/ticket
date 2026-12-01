import java.math.BigDecimal;

public class Seat {
    public Long id;
    public String rowLabel;
    public int seatNumber;
    // seatType: STANDARD | VIP | DOUBLE
    public String seatType = "STANDARD";
    public boolean active = true;
    public Room room;

    public BigDecimal calculatePrice(BigDecimal basePrice) {
        if ("VIP".equalsIgnoreCase(seatType)) return basePrice.multiply(new BigDecimal("1.20"));
        if ("DOUBLE".equalsIgnoreCase(seatType)) return basePrice.multiply(new BigDecimal("1.80"));
        return basePrice;
    }
}
