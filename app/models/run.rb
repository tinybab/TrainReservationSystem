class Run < ApplicationRecord
    belongs_to :run_type
    has_many :cars, dependent: :destroy
    has_many :seats, through: :cars
    has_many :reservations

    attr_accessor :from_station_id, :to_station_id

    def name
        "#{run_type.name} #{run_number}号"
    end

    validates :run_on, :first_station_departure_at, :run_type_id, presence: true
    validates :run_number, uniqueness: { scope: :run_on, message: "が既にこの日付で存在します" }, allow_nil: true
    validate :departure_time_range, on: :operator_create
    validate :common_constraints

    private

    def departure_time_range
        return if first_station_departure_at.blank?
        
        time_str = first_station_departure_at.strftime("%H:%M")
        if time_str < "06:00" || time_str >= "21:00"
            errors.add(:base, "始発駅出発時間は6:00から20:59の間で設定してください。")
        end
    end

    def common_constraints
        if run_on.present?
            if run_on > Date.today + 15.days
                errors.add(:run_on, "は15日先までしか登録できません。")
            end
        end

        if from_station_id.present? && from_station_id == to_station_id
            errors.add(:to_station_id, "は出発駅と異なる駅を選択してください")
        end

        if run_on.present? && first_station_departure_at.present? && !is_up.nil?
            duplicate = Run.where(
                run_on: run_on, 
                is_up: is_up, 
                first_station_departure_at: first_station_departure_at
            ).where.not(id: id)

            if duplicate.exists?
                errors.add(:base, "同じ運行日、方向、出発時刻の便が既に登録されています。")
            end
        end
    end

    public

    def seat_status_for(car_type_id)
        car_type = CarType.find_by(id: car_type_id)
        return { symbol: "-", count: 0 } if car_type.blank?
        available_count = seats.where(cars: { car_type_id: car_type.id })
                               .left_outer_joins(:reservation_seats)
                               .where(reservation_seats: { id: nil })
                               .count

        symbol = if car_type.name == "ファビュラスルーム"
                    if available_count >= 5 then "◎"
                    elsif available_count >= 3 then "◯"
                    elsif available_count >= 1 then "△"
                    else "×"
                    end
                else
                    if available_count >= 20 then "◎"
                    elsif available_count >= 7 then "◯"
                    elsif available_count >= 1 then "△"
                    else "×"
                    end
                end

        { symbol: symbol, count: available_count }
    end
end
