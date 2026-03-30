class ReservationSeat < ApplicationRecord
    belongs_to :reservation
    belongs_to :seat

    def self.is_seat_taken?(seat_id, run_id, from_order, to_order)
        existing_reservations = ReservationSeat.joins(:reservation)
                                            .where(seat_id: seat_id)
                                            .where(reservations: { run_id: run_id })

        existing_reservations.any? do |rs|
            existing_from = rs.reservation.departure_station.section_order
            existing_to = rs.reservation.arrival_station.section_order

            from_order < existing_to && to_order > existing_from
        end
    end
end
