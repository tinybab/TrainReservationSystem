class CarsController < ApplicationController
    before_action :authenticate_user!, only: [:index]
    def index
        @run = Run.find(params[:run_id])
        @cars = @run.cars.order(:car_number)
        @car_type = CarType.find_by(id: params[:car_type_id])

        @from_station_id = params[:from_station_id]
        @to_station_id = params[:to_station_id]
        @date = params[:date]
        @departure_time = params[:departure_time]
        @arrival_time = params[:arrival_time]
        @time_type = params[:time_type]
    end
end
