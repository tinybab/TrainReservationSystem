class Operator::RunsController < ApplicationController
    def new
        @search_date = params[:date] || (Date.today + 1.day).to_s
        @run = Run.new(run_type: RunType.first, run_on: @search_date)
    end

    def create
        @run = Run.new(params.require(:run).permit(
            :run_on, :run_type_id, :first_station_departure_at, :is_up
        ))

        if @run.run_type.present? && @run.run_on.present? && !@run.is_up.nil?
            base_numbers = { "のぞみ" => 1, "ひかり" => 501, "こだま" => 701 }
            base = base_numbers[@run.run_type.name] || 1000
            direction_offset = @run.is_up ? 1 : 0
            last_run = Run.where(run_on: @run.run_on, run_type_id: @run.run_type_id, is_up: @run.is_up)
                        .order(:run_number).last
            @run.run_number = last_run ? last_run.run_number + 2 : base + direction_offset
        end

        if @run.save(context: :operator_create)
            reserved = CarType.find_by!(name: "指定席")
            green    = CarType.find_by!(name: "グリーン席")
            fabulas  = CarType.find_by!(name: "ファビュラスルーム")

            (1..8).each do |num|
                target_type = case num
                            when 1 then fabulas
                            when 4, 5 then green
                            else reserved
                            end
                
                car = @run.cars.create!(car_number: num, car_type: target_type)

                case car.car_type.name
                when "ファビュラスルーム"
                rows_count = 3
                columns = ["A", "B"]
                when "グリーン席"
                rows_count = 8
                columns = ["A", "B", "C", "D"]
                when "指定席"
                rows_count = 8
                columns = ["A", "B", "C", "D", "E"]
                end

                rows_count.times do |i|
                    row_num = i + 1
                    columns.each do |col|
                        car.seats.create!(row: row_num, column: col)
                    end
                end
            end
            redirect_to operator_root_path, notice: "#{@run.name} を登録しました。"
        else
            render :new
        end
    end

    def show
        @run = Run.find(params[:id])
        @cars = @run.cars.order(:car_number)
    end
end
