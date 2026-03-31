class ApplicationController < ActionController::Base
    before_action :update_expiration_time

    private def current_user
        User.find_by(id: cookies.signed[:user_id]) if cookies.signed[:user_id]
    end
    helper_method :current_user

    private def update_expiration_time
        if cookies.signed[:user_id].present?
            cookies.signed[:user_id] = {
                value: cookies.signed[:user_id],
                expires: 5.hours.from_now
            }
        end
    end

    def authenticate_user!
        if current_user.nil?
            session[:forwarding_url] = request.original_url if request.get?
            redirect_to new_login_path, alert: "予約にはログインが必要です。"
        end
    end

    def redirect_back_or(default, options = {})
        url = session[:forwarding_url] || default
        session.delete(:forwarding_url)
        redirect_to url, options
    end
end
