namespace :db do
  namespace :backfill do
    desc 'Link existing Bookings to Pax records via bookings.pax_id when possible'
    task link_booking_paxes: :environment do
      dry_run = ENV['DRY_RUN'].present?
      total = Booking.count
      puts "Bookings total: #{total}"

      created = 0
      bookings = Booking.left_joins(:booking_paxes).where(booking_paxes: { id: nil })
      puts "Bookings with no booking_paxes: #{bookings.count}"

      bookings.find_each do |b|
        pax = nil
        # prefer explicit pax_id column if present
        if b.pax_id.present?
          pax = Pax.find_by(id: b.pax_id)
        end

        # fallback: try to find pax by agency and matching cpf stored somewhere else
        # (no generic fallback available by default)

        if pax
          agency_id = b.agency_id || pax.agency_id
          if dry_run
            puts "[DRY] Would create BookingPax for booking=#{b.id} pax=#{pax.id} agency=#{agency_id}"
            created += 1
          else
            BookingPax.create!(booking_id: b.id, pax_id: pax.id, agency_id: agency_id)
            puts "Created BookingPax for booking=#{b.id} pax=#{pax.id} agency=#{agency_id}"
            created += 1
          end
        else
          # nothing to do for this booking
        end
      end

      if dry_run
        puts "DRY RUN: #{created} bookings would be linked. Re-run without DRY_RUN=1 to apply."
      else
        puts "Completed: #{created} bookings linked to pax via BookingPax."
      end
    end
  end
end
