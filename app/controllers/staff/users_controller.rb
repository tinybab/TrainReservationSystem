class Staff::UsersController < ApplicationController
    before_action :authenticate_user!

    def index
        @users = User.all

        if params[:q].present?
            query = "%#{params[:q]}%"
            @users = @users.where("login_id LIKE ? OR user_fullname LIKE ?", query, query)
        end

        @users = @users.page(params[:page]).per(10)
    end

    def show
        @user = User.find(params[:id])
        @reservations = @user.reservations.order(created_at: :desc).page(params[:page]).per(5)

        @car_types = {}
        @reservations.each do |res|
            @car_types[res.id] = res.reservation_seats.first&.seat&.car&.car_type&.name
        end
    end
end
