class CreateProducts < ActiveRecord::Migration[7.1]
  def change
    create_table :products do |t|
      t.string :name
      t.text :description
      t.string :category
      t.decimal :price
      t.integer :stock
      t.vector :embedding

      t.timestamps
    end
  end
end
