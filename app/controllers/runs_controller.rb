class RunsController < ApplicationController
    def index
        @car_type_ids = CarType.pluck(:name, :id).to_h

        if params[:from_station_id].present? && params[:commit].present?
            session[:last_search] = params.permit(:from_station_id, :to_station_id, :date, :departure_time, :arrival_time, :time_type).to_h
        elsif params[:from_station_id].blank? && session[:last_search].present?
            params.merge!(session[:last_search])
        end
    end
end
