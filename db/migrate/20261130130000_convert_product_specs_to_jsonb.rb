class ConvertProductSpecsToJsonb < ActiveRecord::Migration[7.1]
  def up
    change_column :products, :specs, :jsonb, using: "specs::jsonb", default: {}, null: false
    add_index :products, :specs, using: :gin
  end

  def down
    remove_index :products, :specs
    change_column :products, :specs, :json, using: "specs::json", default: {}, null: false
  end
end
