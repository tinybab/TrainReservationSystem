class Staff::ReservationsController < ApplicationController
    def show
        @reservation = Reservation.find(params[:id])
        @run = @reservation.run
        @reservation_seats = @reservation.reservation_seats.includes(seat: { car: :car_type })
        @car = @reservation_seats.first.seat.car
        sections = Section.where(run_type: @run.run_type)

        order1 = sections.find_by(@run.is_up ? {to_station_id: @reservation.departure_station_id} : {from_station_id: @reservation.departure_station_id}).section_order
        order2 = sections.find_by(@run.is_up ? {from_station_id: @reservation.arrival_station_id} : {to_station_id: @reservation.arrival_station_id}).section_order

        @base_fare = sections.where(section_order: [order1, order2].min..[order1, order2].max).sum(:fee)
        @price_per_person = @base_fare + @car.car_type.extra_fee
        @total_price = @price_per_person * @reservation_seats.count
    end

    def update
        @reservation = Reservation.find(params[:id])
        @reservation.update(is_issued: params[:is_issued])
        redirect_to staff_reservation_path(@reservation), notice: "予約状態を更新しました。"
    end

    def destroy
        @reservation = Reservation.find(params[:id])
        user_id = @reservation.user_id
        @reservation.destroy
        redirect_to staff_user_path(user_id), notice: "予約を削除しました。"
    end
end
