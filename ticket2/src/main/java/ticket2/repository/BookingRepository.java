package ticket2.repository;

import ticket2.entity.Booking;
import ticket2.entity.BookingStatus;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

public interface BookingRepository extends JpaRepository<Booking, Long> {

    List<Booking> findByUserIdOrderByCreatedAtDesc(Long id);

    Optional<Booking> findByIdAndUserId(Long id, Long userId);

    @Query(
            value = "select * from bookings where id = :id and user_id = :userId for update",
            nativeQuery = true
    )
    Optional<Booking> lockByIdAndUserId(@Param("id") Long id, @Param("userId") Long userId);

    List<Booking> findByStatusAndHoldExpiresAtBefore(BookingStatus status, LocalDateTime now);

    long countByStatus(BookingStatus status);
}
