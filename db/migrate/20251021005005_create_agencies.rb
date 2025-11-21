class CreateAgencies < ActiveRecord::Migration[8.0]
  def change
    create_table :agencies do |t|
      t.string :name
      t.string :cnpj
      t.text :address
      t.string :phone
      t.string :email
      t.string :logo
      t.bigint :user_id

      t.timestamps
    end
  end
end
