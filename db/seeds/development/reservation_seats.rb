user = User.find_by!(login_id: "test_taro")
run_type_id = RunType.find_by!(name: "こだま").id
run_id = Run.find_by!(run_on: Date.current, first_station_departure_at: Time.zone.parse("18:30"), run_type_id: run_type_id).id
dep_station = Station.find_by!(station_name: "東京").id
arr_station = Station.find_by!(station_name: "静岡").id

reservation = Reservation.find_by!(
    user_id: user.id,
    run_id: run_id,
    departure_station_id: dep_station,
    arrival_station_id: arr_station
)

car_number = 2
car_id = Car.find_by!(run_id: run_id, car_number: car_number).id

seats = Seat.where(car_id: car_id, row: 1, column: ["A", "B", "C"]).to_a
seats.each do |seat|
  ReservationSeat.create!(
    reservation_id: reservation.id,
    seat_id: seat.id
  )
end