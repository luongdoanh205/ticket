import java.util.ArrayList;
import java.util.List;

public class Cinema {
    public Long id;
    public String name;
    public String address;
    public String phone;
    // status: ACTIVE | INACTIVE
    public String status = "ACTIVE";
    public List<Room> rooms = new ArrayList<>();
}
