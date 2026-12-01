import java.util.ArrayList;
import java.util.List;

public class User {
    public Long id;
    public String fullName;
    public String email;
    public String phone;
    // role: CUSTOMER | STAFF | MANAGER | ADMIN
    public String role = "CUSTOMER";
    // status: ACTIVE | LOCKED
    public String status = "ACTIVE";
    public String passwordHash;
    public List<Booking> bookings = new ArrayList<>();
    public List<Booking> counterSales = new ArrayList<>();
}
