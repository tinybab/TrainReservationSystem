class User < ApplicationRecord
    validates :login_id, presence: true,
        length:{ minimum: 6, maximum: 20},
        format: {with: /\A[a-zA-Z@¥&!$_\d]+\z/, allow_blank: true},
        uniqueness: {case_sensitive: true}
    
    validates :user_fullname,presence: true,
        length:{maximum:20}
    
    validates :password,presence: true,
        length:{ minimum: 6, maximum: 20},
        format: {with: /\A(?=.*?[a-z])(?=.*?[A-Z])(?=.*?\d)(?=.*?[@¥!&$])/, allow_blank: true}

    attr_accessor :current_password
    validates :password, presence: { if: :current_password }   
end
