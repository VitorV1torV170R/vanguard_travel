class AddThemeToAgencies < ActiveRecord::Migration[8.0]
  def change
    add_column :agencies, :theme_mode, :string, default: 'light', null: false
    add_column :agencies, :foreground_color, :string, default: '#1f2937', null: false
    add_column :agencies, :background_color, :string, default: '#ffffff', null: false

    add_index :agencies, :theme_mode
  end
end
