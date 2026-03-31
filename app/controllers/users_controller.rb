class UsersController < ApplicationController
    def new
        @user = User.new
    end

    def create
        @user = User.new
        @user.login_id      = params[:user][:login_id]
        @user.user_fullname = params[:user][:user_fullname]
        @user.password      = params[:user][:password]
        @user.password_confirmation = params[:user][:password_confirmation]
        @user.role = 0 

        if @user.save
            cookies.signed[:user_id] = {
            value: @user.id,
            expires: 1.day.from_now
            }
            redirect_to root_path, notice: "会員登録が完了しました！"
        else
            render :new
        end
    end

    def show
        @user = current_user
        @reservations = @user.reservations.includes(:run, :departure_station, :arrival_station).order(created_at: :desc)
    end

    def edit
        @user = current_user
    end

    def update
        @user = current_user

        attrs = params.require(:user).permit(:user_fullname, :password, :password_confirmation)

        if @user.update(attrs)
            redirect_to user_path(@user), notice: "会員情報を更新しました。"
        else
            render :edit
        end
    end

    def destroy
        @user = current_user
        @user.destroy
        reset_session
        redirect_to root_path, notice: "退会手続きが完了しました。"
    end
end
