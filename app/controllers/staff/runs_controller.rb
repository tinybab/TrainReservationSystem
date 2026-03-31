class Staff::RunsController < ApplicationController
    def show
        @run = Run.find(params[:id])
        @reservations = @run.reservations
                            .includes(:user)
                            .order(created_at: :asc)

        if params[:search_params].present?
        @from_station_id = params[:search_params][:from_station_id]
        @to_station_id   = params[:search_params][:to_station_id]
        @date            = params[:search_params][:date]
        end
    end
end
