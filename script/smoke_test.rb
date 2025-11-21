# Smoke test script
# Executa um conjunto de operações via ActionDispatch::Integration::Session
# para validar fluxos críticos: auth, agencies CRUD, passengers, bookings, invite, quick_access

puts "Starting smoke test..."
require_relative "../config/environment"
# Allow the default test/dev host used by integration session (prevents Blocked hosts error)
Rails.application.config.hosts << 'www.example.com' unless Rails.application.config.hosts.include?('www.example.com')
Rails.application.config.hosts << 'localhost' unless Rails.application.config.hosts.include?('localhost')
Rails.application.config.hosts << '127.0.0.1' unless Rails.application.config.hosts.include?('127.0.0.1')
begin
  # Remove HostAuthorization middleware in this runner context to avoid blocked host errors
  Rails.application.config.middleware.delete(ActionDispatch::HostAuthorization)
rescue => e
  # ignore if deletion is not permitted in this environment
  puts "Warning: could not delete HostAuthorization middleware: #{e.message}"
end

begin
  app = ActionDispatch::Integration::Session.new(Rails.application)
  # Ensure the integration session uses an allowed host to avoid host authorization
  app.host! 'www.example.com'

  # helper to GET a path and extract authenticity_token from the form
  def extract_authenticity_token(session)
    body = session.response.body.to_s
    m = body.match(/name="authenticity_token" value="([^"]+)"/)
    m ? m[1] : nil
  end

  def get_and_token(session, path)
    session.get path
    token = extract_authenticity_token(session)
    return token
  end

  owner = User.create!(email: 'smoke_owner@example.com', password: 'password', password_confirmation: 'password')
  partner = User.create!(email: 'smoke_partner@example.com', password: 'password', password_confirmation: 'password')
  puts "Created users: #{owner.email}, #{partner.email}"

  # Sign in owner: GET sign_in first to obtain authenticity_token
  puts "[debug] about to GET /users/sign_in"
  get_and_token(app, '/users/sign_in')
  puts "[debug] completed GET /users/sign_in; response status=#{app.response&.status}"
  token = extract_authenticity_token(app)
  puts "[debug] extracted token length=#{token&.length}"
  app.post '/users/sign_in', params: { authenticity_token: token, user: { email: owner.email, password: 'password' } }
  unless app.response && (200..399).include?(app.response.status)
    raise "Sign in failed: status=#{app.response&.status} body=#{app.response&.body}"
  end
  puts "Owner signed in (status=#{app.response.status})"

  # Create agency
  agency_params = {
    agency: {
      name: 'Smoke Agency',
      color: '#008060',
      theme_mode: 'light',
      foreground_color: '#000000',
      background_color: '#ffffff'
    }
  }
  # Create agency: GET new agency form to get token
  get_and_token(app, '/agencies/new')
  agency_token = extract_authenticity_token(app)
  app.post '/agencies', params: agency_params.merge(authenticity_token: agency_token)
  puts "Create agency response status=#{app.response.status}"
  agency = Agency.find_by(name: 'Smoke Agency')
  raise "Agency not created" unless agency
  puts "Agency created id=#{agency.id}"

  # Invite partner
  # Invite partner: GET edit agency form to get token
  get_and_token(app, "/agencies/#{agency.id}/edit")
  invite_token = extract_authenticity_token(app)
  app.post "/agencies/#{agency.id}/invite_user", params: { authenticity_token: invite_token, email: partner.email }
  puts "Invite partner response status=#{app.response.status}"
  partner.reload
  puts "Partner agency_id=#{partner.agency_id}"

  # Create passenger via agencies/passengers
  pax_params = { booking_pax: { name: 'Smoke Pax', cpf: '11144477735', email: 'pax@example.com' } }
  # Create passenger: GET new passenger form to get token
  get_and_token(app, '/agencies/passengers/new')
    pax_token = extract_authenticity_token(app)
    pax_params = { pax: { name: 'Smoke Pax', cpf: '11144477735', email: 'pax@example.com' } }
    app.post '/agencies/passengers', params: pax_params.merge(authenticity_token: pax_token)
    puts "Passenger create status=#{app.response.status}"
    pax = Pax.find_by(email: 'pax@example.com')
  raise "Passenger not created" unless pax
  puts "Passenger created id=#{pax.id} cpf=#{pax.cpf}"

  # Create booking using book_pax_id
  booking_params = { booking: { pnr: 'SMKPNR1', booking_date: Date.today.to_s, airline: 'TEST', total_passengers: 1 } }
  # Create booking: GET new booking form to get token
  get_and_token(app, '/agencies/bookings/new')
  booking_token = extract_authenticity_token(app)
  app.post '/agencies/bookings', params: booking_params.merge(authenticity_token: booking_token)
  puts "Booking create status=#{app.response.status}"
  booking = Booking.find_by(pnr: 'SMKPNR1')
  raise "Booking not created" unless booking
  # associate pax to booking
  booking.booking_paxes.find_or_create_by!(pax_id: pax.id, agency_id: booking.agency_id)
  puts "Booking created id=#{booking.id} agency_id=#{booking.agency_id}"

  # Sign out owner
  app.delete '/users/sign_out'
  puts "Signed out owner (status=#{app.response.status})"

  # Passenger quick access from fresh session: GET access form to obtain token
  sess = ActionDispatch::Integration::Session.new(Rails.application)
  sess.host! 'www.example.com'
  get_and_token(sess, '/passenger/access')
  quick_token = extract_authenticity_token(sess)
  sess.post '/passenger/quick_access', params: { authenticity_token: quick_token, cpf: pax.cpf, pnr: booking.pnr }
  puts "Quick access post status=#{sess.response.status} location=#{sess.response.location}"
  sess.get "/passenger/bookings/#{booking.id}"
  puts "Passenger booking show status=#{sess.response.status}"

  puts "Smoke test finished successfully"
rescue => e
  puts "Smoke test failed: #{e.class} #{e.message}"
  puts e.backtrace.join("\n")
ensure
  begin
    Booking.where(pnr: 'SMKPNR1').destroy_all
  Pax.where(email: 'pax@example.com').destroy_all
    Agency.where(name: 'Smoke Agency').destroy_all
    User.where(email: ['smoke_owner@example.com', 'smoke_partner@example.com']).destroy_all
    puts 'Cleanup done'
  rescue => cleanup_e
    puts "Cleanup failed: #{cleanup_e.class} #{cleanup_e.message}"
  end
end
