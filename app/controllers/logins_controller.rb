class LoginsController < ApplicationController
    def create
        user = User.find_by(login_id: params[:login_id])
        if user&.authenticate(params[:password])
            cookies.signed[:user_id] = {
                value: user.id,
                expires: 5.hours.from_now
            }
            success_message = "ログインしました"
            if user.role == 2
                return redirect_to operator_root_path, notice: success_message
            end

            if session[:forwarding_url].present?
                redirect_back_or(root_path, notice: success_message)
            else
                case user.role
                when 1
                    redirect_to staff_root_path, notice: success_message
                else
                    redirect_to root_path, notice: success_message
                end
            end
        else
            flash.alert = "名前とパスワードが一致しません"
            render "new"
        end
    end

    def destroy
        cookies.delete(:user_id)
        redirect_to :root, notice: "ログアウトしました"
    end
end
