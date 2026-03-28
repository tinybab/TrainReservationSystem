reserved = CarType.find_by!(name: "指定席")
green = CarType.find_by!(name: "グリーン席")
fabulas = CarType.find_by!(name: "ファビュラスルーム")

Run.all.each do |run|
  (1..8).each do |num|
    target = case num
             when 1 then fabulas
             when 4, 5 then green
             else reserved
             end
    
    
    Car.create!(
      run: run,
      car_number: num,
      car_type: target
    )
  end
end
