package ticket2.repository;

import ticket2.entity.Showtime;
import ticket2.entity.ShowtimeStatus;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

public interface ShowtimeRepository extends JpaRepository<Showtime, Long> {

    @Query(value = "select * from showtimes where id = :id for update", nativeQuery = true)
    Optional<Showtime> lockById(@Param("id") Long id);

    List<Showtime> findByMovieIdAndRoomCinemaIdAndStartAtBetweenAndStatusNot(
            Long movie, Long cinema, LocalDateTime from, LocalDateTime to, ShowtimeStatus status);

    List<Showtime> findByMovieIdAndStartAtBetweenAndStatusNot(
            Long movie, LocalDateTime from, LocalDateTime to, ShowtimeStatus status);

    List<Showtime> findByRoomCinemaIdAndStartAtBetweenAndStatusNot(
            Long cinema, LocalDateTime from, LocalDateTime to, ShowtimeStatus status);

    List<Showtime> findByStartAtBetweenAndStatusNot(
            LocalDateTime from, LocalDateTime to, ShowtimeStatus status);
}
