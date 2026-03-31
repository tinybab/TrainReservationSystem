class ReservationSeatsController < ApplicationController
    before_action :authenticate_user!
    def index
        @reservation = current_user.reservations.find(params[:reservation_id])
        @reservation_seats = @reservation.reservation_seats.includes(seat: { car: :car_type })
        @run = @reservation.run
        sections = Section.where(run_type: @run.run_type)
        from_id = @reservation.departure_station_id
        to_id   = @reservation.arrival_station_id
        order1 = sections.find_by(@run.is_up ? {to_station_id: from_id} : {from_station_id: from_id}).section_order
        order2 = sections.find_by(@run.is_up ? {from_station_id: to_id} : {to_station_id: to_id}).section_order
        @base_fare = sections.where(section_order: [order1, order2].min..[order1, order2].max).sum(:fee)
        @extra_fee = @reservation_seats.first.seat.car.car_type.extra_fee
        @price_per_person = @base_fare + @extra_fee
        @total_price = @price_per_person * @reservation_seats.count
    end
end
