class CreateCars < ActiveRecord::Migration[7.0]
  def change
    create_table :cars do |t|
      t.references :run, null: false, foreign_key: true
      t.references :car_type, null: false, foreign_key: true
      t.string :car_number, null: false

      t.timestamps
    end
  end
end
