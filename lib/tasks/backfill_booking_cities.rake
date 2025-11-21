namespace :db do
  namespace :backfill do
    desc 'Backfill bookings.origin_city and bookings.destination_city from airport ids'
    task booking_cities: :environment do
      dry_run = ENV['DRY_RUN'].present?
      total = Booking.count
      puts "Bookings total: ", total

      to_update = 0
      Booking.find_each do |b|
        updated = false

        # Try using explicit airport FK first
        if b.origin_city.blank?
          if b.origin_airport_id.present?
            city = Airport.find_by(id: b.origin_airport_id)&.city
            if city.present?
              puts "[#{b.id}] origin_city -> #{city} (from origin_airport_id)" unless dry_run
              b.update_column(:origin_city, city) unless dry_run
              updated = true unless dry_run
            end
          else
            # Fallback: try to infer from first flight origin code
            first_flight = b.flights.order(:id).first
            if first_flight&.origin.present?
              airport = Airport.find_by(code: first_flight.origin)
              if airport&.city.present?
                puts "[#{b.id}] origin_city -> #{airport.city} (from flight origin code #{first_flight.origin})" unless dry_run
                b.update_column(:origin_city, airport.city) unless dry_run
                # also set FK if missing
                b.update_column(:origin_airport_id, airport.id) unless dry_run
                updated = true unless dry_run
              end
            end
          end
        end

        if b.destination_city.blank?
          if b.destination_airport_id.present?
            city = Airport.find_by(id: b.destination_airport_id)&.city
            if city.present?
              puts "[#{b.id}] destination_city -> #{city} (from destination_airport_id)" unless dry_run
              b.update_column(:destination_city, city) unless dry_run
              updated = true unless dry_run
            end
          else
            # Fallback: try to infer from first flight destination code
            first_flight = b.flights.order(:id).first
            if first_flight&.destination.present?
              airport = Airport.find_by(code: first_flight.destination)
              if airport&.city.present?
                puts "[#{b.id}] destination_city -> #{airport.city} (from flight destination code #{first_flight.destination})" unless dry_run
                b.update_column(:destination_city, airport.city) unless dry_run
                b.update_column(:destination_airport_id, airport.id) unless dry_run
                updated = true unless dry_run
              end
            end
          end
        end

        to_update += 1 if updated
      end

      if dry_run
        puts "DRY RUN: #{to_update} bookings would be updated. Rerun without DRY_RUN=1 to apply."
      else
        puts "Backfill completed. #{to_update} bookings updated."
      end
    end
  end
end
