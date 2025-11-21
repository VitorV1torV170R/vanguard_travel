class CreateAlerts < ActiveRecord::Migration[8.0]
  def change
    create_table :alerts do |t|
      t.string :alert_type
      t.datetime :scheduled_time
      t.datetime :sent_at
      t.string :status
      t.string :delivery_method
      t.text :message_content
      t.bigint :booking_id

      t.timestamps
    end
  end
end
