class InsertCghAirport < ActiveRecord::Migration[7.0]
  def up
    execute <<~SQL
      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'CGH', 'Congonhas', 'São Paulo (SP)', 'Brazil', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'CGH');
    SQL
  end

  def down
    execute "DELETE FROM airports WHERE code = 'CGH';"
  end
end
