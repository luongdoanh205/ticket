import java.util.ArrayList;
import java.util.List;
import java.time.LocalDate;

public class Movie {
    public Long id;
    public String title;
    public String description;
    public int durationMinutes;
    public LocalDate releaseDate;
    public String director;
    public String castNames;
    public String posterUrl;
    // status: COMING_SOON | NOW_SHOWING | ENDED
    public String status = "COMING_SOON";
    public List<Genre> genres = new ArrayList<>();
    public List<Showtime> showtimes = new ArrayList<>();

    public List<Showtime> getShowtimes(LocalDate date) {
        return showtimes.stream().filter(showtime -> showtime.startAt.toLocalDate().equals(date)).toList();
    }
}
