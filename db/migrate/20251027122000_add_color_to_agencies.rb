class AddColorToAgencies < ActiveRecord::Migration[8.0]
  def change
    add_column :agencies, :color, :string, default: '#008060', null: false
  end
end
