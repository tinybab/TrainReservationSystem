class UsersController < ApplicationController
    def new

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

    end

    def edit

    end

    def update

    end

    def destroy
    end
end
