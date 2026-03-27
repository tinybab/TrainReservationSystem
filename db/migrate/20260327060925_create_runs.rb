class CreateRuns < ActiveRecord::Migration[7.0]
  def change
    create_table :runs do |t|
      t.integer :run_number, null: false
      t.date :run_on, null:false
      t.boolean :is_up, null:false
      t.time :first_station_departure_at, null:false
      t.references :run_type, null:false
      t.timestamps
    end
  end
end

