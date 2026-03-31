class ReservationsController < ApplicationController
    def create
        @run = Run.find(params[:run_id])
        if params[:back]
            redirect_to run_car_seats_path(
                @run,
                car_id: params[:car_id],
                seat_ids: params[:seat_ids],
                from_station_id: params[:from_station_id],
                to_station_id: params[:to_station_id],
            )
            return
        end

        if params[:seat_ids].present?
            req_start_order = Section.find_by(run_type_id: @run.run_type_id, from_station_id: params[:from_station_id])&.section_order
            req_end_order   = Section.find_by(run_type_id: @run.run_type_id, to_station_id: params[:to_station_id])&.section_order

            if req_start_order && req_end_order
                is_occupied = ReservationSeat.joins(:reservation)
                                .joins("INNER JOIN sections AS s_start ON s_start.run_type_id = #{@run.run_type_id} AND s_start.from_station_id = reservations.departure_station_id")
                                .joins("INNER JOIN sections AS s_end ON s_end.run_type_id = #{@run.run_type_id} AND s_end.to_station_id = reservations.arrival_station_id")
                                .where(reservations: { run_id: @run.id })
                                .where(seat_id: params[:seat_ids])
                                .where("s_start.section_order <= ?", req_end_order)
                                .where("s_end.section_order >= ?", req_start_order)
                                .exists?

                if is_occupied
                    redirect_to run_car_seats_path(@run, car_id: params[:car_id], from_station_id: params[:from_station_id], to_station_id: params[:to_station_id]), 
                            alert: "選択された区間（またはその一部）で既に予約されています。"
                    return
                end
            end
        end

        @reservation = Reservation.new(
            run_id: @run.id,
            user_id: current_user&.id,
            departure_station_id: params[:from_station_id],
            arrival_station_id: params[:to_station_id],
            holder_name: params[:holder_name]
        )

        if current_user&.role == 1
            @reservation.is_issued = true
        end
        
        if @reservation.save
            if params[:seat_ids].present?
                params[:seat_ids].each do |seat_id|
                    @reservation.reservation_seats.create!(seat_id: seat_id)
                end
            end
            redirect_to complete_run_reservations_path(@run)
        else
            redirect_to run_car_seats_path(
                        @run, 
                        car_id: params[:car_id], 
                        from_station_id: params[:from_station_id], 
                        to_station_id: params[:to_station_id]
                        ), 
                        alert: @reservation.errors.full_messages.first
        end
    end

    def confirm
        @run = Run.find(params[:run_id])

        from_id = params[:from_station_id]
        to_id   = params[:to_station_id]

        @from_station = Station.find_by(id: from_id)
        @to_station = Station.find_by(id: to_id)
        @car = Car.find_by(id: params[:car_id])
        @seat_ids = params[:seat_ids]

        if params[:holder_name].present? && params[:holder_name].length > 20
            redirect_to run_car_seats_path(
            @run, 
            @car, 
            from_station_id: from_id, 
            to_station_id: to_id,
            date: params[:date],
            seat_ids: @seat_ids,
            holder_name: params[:holder_name]
            ), alert: "予約者名は20文字以内で入力してください。"
            return
        end

        @selected_seats = Seat.where(id: @seat_ids).order(:row_num, :column)

        sections = Section.where(run_type: @run.run_type)

        order1 = sections.find_by(@run.is_up ? {to_station_id: @from_station.id} : {from_station_id: @from_station.id}).section_order
        order2 = sections.find_by(@run.is_up ? {from_station_id: @to_station.id} : {to_station_id: @to_station.id}).section_order

        base_fare = sections.where(section_order: [order1, order2].min..[order1, order2].max).sum(:fee)
        
        # 1人あたりの料金と合計
        @price_per_person = base_fare + @car.car_type.extra_fee
        @total_price = @price_per_person * @selected_seats.count
    end

    def complete
        @run = Run.find(params[:run_id])
        @reservation = Reservation.where(run_id: @run.id).last
    end


    def destroy
        @reservation = current_user.reservations.find(params[:id])

        if @reservation.is_issued
            redirect_to reservation_reservation_seats_path(@reservation), alert: "発券済みの予約は削除できません。"
            return
        else
            @reservation.destroy
            redirect_to user_path(current_user), notice: "予約を削除しました。"
            return
        end
    end
end
