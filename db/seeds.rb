# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
Agency.find_or_create_by!(name: 'Vanguard Demo') do |a|
	a.cnpj = '00.000.000/0001-00'
	a.address = 'Rua Exemplo, 123'
	a.phone = '+55 11 99999-0000'
	a.email = 'demo@vanguard.local'
end

agency = Agency.find_by(name: 'Vanguard Demo')

admin = User.find_or_initialize_by(email: 'admin@vanguard.local')
if admin.new_record?
	admin.name = 'Admin Demo'
	admin.password = 'password123'
	admin.password_confirmation = 'password123'
	admin.role = 'admin'
	admin.agency = agency
	admin.save!
end

pax = Pax.find_or_create_by!(cpf: '00000000191') do |p|
	p.name = 'Cliente Demo'
	p.email = 'cliente@demo.local'
	p.phone = '+55 11 98888-0000'
	p.agency_id = agency.id
end

booking = Booking.find_or_create_by!(pnr: 'DEMO123') do |b|
	b.booking_date = 2.days.from_now
	b.status = 'confirmed'
	b.airline = 'DemoAir'
	b.total_passengers = 1
	b.notes = 'Reserva de demonstração'
	b.agency = agency
end

# Associate pax to booking via booking_paxes
booking.booking_paxes.find_or_create_by!(pax_id: pax.id, agency_id: agency.id)

Flight.find_or_create_by!(flight_number: 'DV100') do |f|
	f.origin = 'GRU'
	f.destination = 'GIG'
	f.departure_time = 3.days.from_now.change(hour: 9)
	f.arrival_time = 3.days.from_now.change(hour: 11)
	f.airline = 'DemoAir'
	f.seat_number = '12A'
	f.baggage_allowance = '1x23kg'
	f.booking = booking
end

puts "Seeds carregados: admin@vanguard.local / password123 (admin) e reserva DEMO123"
