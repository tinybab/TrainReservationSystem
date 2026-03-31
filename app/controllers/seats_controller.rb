class SeatsController < ApplicationController
    def index
        @run = Run.find(params[:run_id])
        @car = Car.find(params[:car_id])
        @from_station_id = params[:from_station_id].to_i
        @to_station_id = params[:to_station_id].to_i
        @date = params[:date]
        @departure_time = params[:departure_time]
        @arrival_time = params[:arrival_time]
        @time_type = params[:time_type]

        station_orders = Station.pluck(:id, :station_order).to_h
        
        my_start = station_orders[@from_station_id]
        my_end = station_orders[@to_station_id]
        
        existing_res_seats = ReservationSeat.joins(:reservation)
                                .where(reservations: { run_id: @run.id })
                                .where(seat_id: @car.seats.pluck(:id))
                                .select("reservation_seats.seat_id, reservations.departure_station_id, reservations.arrival_station_id")

        @taken_seat_ids = existing_res_seats.each_with_object([]) do |rs, ids|
            ex_start = station_orders[rs.departure_station_id]
            ex_end = station_orders[rs.arrival_station_id]
            if my_start < ex_end && my_end > ex_start
                ids << rs.seat_id
            end
        end
        
        @seat_rows = @car.seats.order(:row, :column).group_by(&:row)
        @aisle_column = case @car.car_type.name
                        when "指定席" then "C"
                        when "グリーン席" then "B"
                        when "ファビュラスルーム" then "A"
                        end
    end

    def show
    end
end
