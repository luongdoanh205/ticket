import java.util.ArrayList;
import java.util.List;

public class Genre {
    public Long id;
    public String name;
    public String description;
    public List<Movie> movies = new ArrayList<>();
}
