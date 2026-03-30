class CarType < ApplicationRecord
    has_many :cars
    def extra_fee
        case name
        when "指定席" then 0
        when "グリーン席"    then 5000
        when "ファビュラスルーム" then 20000
        else 0 # 該当しない場合のデフォルト
        end
    end
end
