class Reservation < ApplicationRecord
    belongs_to :user
    belongs_to :run

    belongs_to :departure_station, class_name: "Station"
    belongs_to :arrival_station, class_name: "Station"

    has_many :reservation_seats, dependent: :destroy

    has_many :seats, through: :reservation_seats
    
    validates :holder_name, presence: true, length: { maximum: 20 }
end
