Car.all.each do |car|
    case car.car_type.name
    when "ファビュラスルーム"
        rows = 3
        columns = ["A", "B"]
    when "グリーン席"
        rows = 8
        columns = ["A", "B", "C", "D"]
    when "指定席"
        rows = 8
        columns = ["A", "B", "C", "D","E"]
    end

    rows.times do |i|
        row_num = i + 1
        columns.each do |col|
            Seat.create!(
                car: car,
                row: row_num,
                column: col
            )
        end
    end
end