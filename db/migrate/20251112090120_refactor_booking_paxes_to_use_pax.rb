class RefactorBookingPaxesToUsePax < ActiveRecord::Migration[8.0]
  disable_ddl_transaction!

  def up
    # add pax_id and ensure booking_id exists on booking_paxes
    add_column :booking_paxes, :pax_id, :bigint unless column_exists?(:booking_paxes, :pax_id)

    if column_exists?(:booking_paxes, :bookings_id)
      rename_column :booking_paxes, :bookings_id, :booking_id
    else
      add_column :booking_paxes, :booking_id, :bigint unless column_exists?(:booking_paxes, :booking_id)
    end

    # Temporary minimal models for migration (use Class.new inside method to avoid
    # defining a class body inside another method — class definitions are not
    # allowed inside method bodies in Ruby)
    migration_pax_klass = Class.new(ActiveRecord::Base) do
      self.table_name = 'paxes'
    end

    migration_booking_pax_klass = Class.new(ActiveRecord::Base) do
      self.table_name = 'booking_paxes'
    end

    migration_pax_klass.reset_column_information
    migration_booking_pax_klass.reset_column_information

    # For each existing booking_pax row, create a Pax and link it
    migration_booking_pax_klass.find_each do |bp|
      pax = migration_pax_klass.create!(
        name: bp.name,
        cpf: bp.cpf,
        email: bp.email,
        phone: bp.phone,
        notification_pref: bp.notification_pref,
        agency_id: bp.agency_id
      )
      bp.update_column(:pax_id, pax.id)
    end

  # remove passenger columns from booking_paxes (keep pax_id, booking_id, agency_id, timestamps)
  remove_column :booking_paxes, :name if column_exists?(:booking_paxes, :name)
  remove_column :booking_paxes, :cpf if column_exists?(:booking_paxes, :cpf)
  remove_column :booking_paxes, :email if column_exists?(:booking_paxes, :email)
  remove_column :booking_paxes, :phone if column_exists?(:booking_paxes, :phone)
  remove_column :booking_paxes, :notification_pref if column_exists?(:booking_paxes, :notification_pref)
  end

  def down
    # add back simple columns (data won't be restored)
    add_column :booking_paxes, :name, :string unless column_exists?(:booking_paxes, :name)
    add_column :booking_paxes, :cpf, :string unless column_exists?(:booking_paxes, :cpf)
    add_column :booking_paxes, :email, :string unless column_exists?(:booking_paxes, :email)
    add_column :booking_paxes, :phone, :string unless column_exists?(:booking_paxes, :phone)
    add_column :booking_paxes, :notification_pref, :string unless column_exists?(:booking_paxes, :notification_pref)
    add_column :booking_paxes, :agency_id, :bigint unless column_exists?(:booking_paxes, :agency_id)

    remove_column :booking_paxes, :pax_id if column_exists?(:booking_paxes, :pax_id)
    # rename booking_id back if needed
    if column_exists?(:booking_paxes, :booking_id) && !column_exists?(:booking_paxes, :bookings_id)
      rename_column :booking_paxes, :booking_id, :bookings_id
    end
  end
end
