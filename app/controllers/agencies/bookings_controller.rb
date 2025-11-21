class Agencies::BookingsController < Agencies::ApplicationController
  before_action :set_booking, only: [:show, :edit, :update, :destroy, :generate_direct_link]

  def index
    # listar apenas bookings da agência do usuário e pré-carregar aeroportos + flights
    @bookings = current_user.agency.bookings.includes(:origin_airport, :destination_airport, :flights).order(created_at: :desc)
  end

  def show
  end

  def new
    @booking = Booking.new
    # if there are prefilled params (e.g. coming from a link), populate display values
    populate_airport_search_values(@booking, params[:booking]) if params[:booking].present?
  end

  def create
    # try to resolve any airport ids from autocomplete inputs before building booking
    resolve_airports_in_params
    @booking = Booking.new(booking_params)

    # atribuir à agência do usuário autenticado quando disponível (sempre forçar)
    unless current_user&.agency.present?
      redirect_to new_agency_path, alert: 'Você precisa pertencer a uma agência para criar reservas.' and return
    end
    @booking.agency = current_user.agency

    # defer passenger linking until after booking is successfully saved
    pax_cpf = params.dig(:booking, :pax_cpf).to_s.gsub(/\D/, '')

    # Fill denormalized city fields from resolved airports or search text
    assign_booking_cities(@booking, params[:booking])

    # Validate we were able to resolve origin/destination cities (avoid creating incomplete bookings)
    if @booking.origin_city.blank? || @booking.destination_city.blank?
      populate_airport_search_values(@booking, params[:booking])
      @booking.errors.add(:base, 'Não foi possível resolver Origem e/ou Destino — selecione um aeroporto válido na lista de sugestões.')
      render :new, status: :unprocessable_entity and return
    end

    if @booking.save
      # wrap related side-effects in a transaction to avoid partial state
      Booking.transaction do
        # associe pax se enviado
        if pax_cpf.present?
          pax = current_user.agency.paxes.find_by(cpf: pax_cpf)
          if pax
              @booking.booking_paxes.find_or_create_by!(pax_id: pax.id, agency_id: current_user.agency.id)
              # also set legacy pax_id for easy lookup in views
              @booking.update_column(:pax_id, pax.id) if @booking.pax_id.blank?
          end
        end

        # Create/update flights (pass params so we can fallback to search text when airport associations are missing)
        create_outbound_flight(@booking, params[:booking])
        if @booking.trip_type == 'round_trip'
          create_return_flight(@booking, params[:booking])
        end
      end

      redirect_to agencies_booking_path(@booking), notice: 'Reserva criada com sucesso.'
    else
      # ensure form display values populated when re-rendering the form
      populate_airport_search_values(@booking, params[:booking])
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    # try to resolve any airport ids from autocomplete inputs before updating booking
    resolve_airports_in_params
    # Update booking attributes first
    if @booking.update(booking_params)
      # after mass-assignment, ensure denormalized city fields kept in sync
      assign_booking_cities(@booking, params[:booking])

      # Validate we were able to resolve origin/destination cities
      if @booking.origin_city.blank? || @booking.destination_city.blank?
        populate_airport_search_values(@booking, params[:booking])
        @booking.errors.add(:base, 'Não foi possível resolver Origem e/ou Destino — selecione um aeroporto válido na lista de sugestões.')
        render :edit, status: :unprocessable_entity and return
      end

      @booking.save if @booking.changed?
      # Ensure flights reflect updated booking data (pass params for fallback resolution)
      create_outbound_flight(@booking, params[:booking])
      if @booking.trip_type == 'round_trip'
        create_return_flight(@booking, params[:booking])
      else
        # remove any existing return flights when trip_type is no longer round_trip
        # keep only the first (outbound) flight and remove the rest
        @booking.flights.order(:id).offset(1).destroy_all if @booking.flights.any?
      end
      redirect_to agencies_booking_path(@booking), notice: 'Reserva atualizada com sucesso.'
    else
      # set display values (set_booking already ran before update)
      populate_airport_search_values(@booking, params[:booking])
      render :edit, status: :unprocessable_entity
    end
  end

  private

    # Assign origin_city and destination_city on booking based on resolved airport ids
    # or fallback to the visible search text when appropriate.
    def assign_booking_cities(booking, params_booking = nil)
      # origin
      origin_city = nil
      if booking.origin_airport_id.present?
        origin_city = Airport.find_by(id: booking.origin_airport_id)&.city
      end
      if origin_city.blank? && params_booking.present?
        # try to resolve via provided search text or code
        search = params_booking[:origin_search].presence || params[:origin_search].presence
        if search.present?
          a = Airport.find_by(code: search) || Airport.where('name ILIKE ? OR city ILIKE ?', "%#{search}%", "%#{search}%").first
          origin_city = a&.city
        end
      end
      booking.origin_city = origin_city if origin_city.present?

      # destination
      dest_city = nil
      if booking.destination_airport_id.present?
        dest_city = Airport.find_by(id: booking.destination_airport_id)&.city
      end
      if dest_city.blank? && params_booking.present?
        search = params_booking[:destination_search].presence || params[:destination_search].presence
        if search.present?
          b = Airport.find_by(code: search) || Airport.where('name ILIKE ? OR city ILIKE ?', "%#{search}%", "%#{search}%").first
          dest_city = b&.city
        end
      end
      booking.destination_city = dest_city if dest_city.present?
    end

  public

  def destroy
    @booking.destroy
    redirect_to agencies_bookings_path, notice: 'Reserva excluída com sucesso.'
  end

  def generate_direct_link
    # Lógica de geração de link direto (simples, sem expiração avançada)
    @direct_link = passenger_booking_url(@booking)
    @direct_link_pnr = passenger_booking_by_pnr_url(@booking.pnr)
    flash[:notice] = "Link direto (id): #{@direct_link}\nLink direto (pnr): #{@direct_link_pnr}"
    redirect_to agencies_booking_path(@booking)
  end

  def schedule_alert
    SimpleAlertJob.perform_later(@booking.id)
    redirect_to agencies_booking_path(@booking), notice: 'Alerta agendado para esta reserva.'
  end

  private
    def set_booking
      # preload airports and flights to avoid extra queries in views
      @booking = current_user.agency.bookings.includes(:origin_airport, :destination_airport, :flights).find(params[:id])
      # populate helper search text values used by the form so text inputs render correctly
      populate_airport_search_values(@booking)
    end

    def populate_airport_search_values(booking, params_booking = nil)
      # Outbound
      if booking.origin_airport.present?
        @origin_search_text = "#{booking.origin_airport.city} (#{booking.origin_airport.country}) - #{booking.origin_airport.code} - #{booking.origin_airport.name}"
        @origin_search_id = booking.origin_airport_id
      elsif params_booking && params_booking[:origin_search].present?
        @origin_search_text = params_booking[:origin_search]
        @origin_search_id = params_booking[:origin_airport_id].presence
      elsif booking.flights.order(:id).first&.origin.present?
        code = booking.flights.order(:id).first.origin
        airport = code.present? ? Airport.find_by(code: code) : nil
        @origin_search_text = airport ? "#{airport.city} (#{airport.country}) - #{airport.code} - #{airport.name}" : code
        @origin_search_id = airport&.id
      end

      if booking.destination_airport.present?
        @destination_search_text = "#{booking.destination_airport.city} (#{booking.destination_airport.country}) - #{booking.destination_airport.code} - #{booking.destination_airport.name}"
        @destination_search_id = booking.destination_airport_id
      elsif params_booking && params_booking[:destination_search].present?
        @destination_search_text = params_booking[:destination_search]
        @destination_search_id = params_booking[:destination_airport_id].presence
      elsif booking.flights.order(:id).first&.destination.present?
        code = booking.flights.order(:id).first.destination
        airport = code.present? ? Airport.find_by(code: code) : nil
        @destination_search_text = airport ? "#{airport.city} (#{airport.country}) - #{airport.code} - #{airport.name}" : code
        @destination_search_id = airport&.id
      end

      # Return (second flight)
      second = booking.flights.order(:id)[1]
      if second.present?
        if (a = second.origin_airport)
          @return_origin_search_text = "#{a.city} (#{a.country}) - #{a.code} - #{a.name}"
          @return_origin_search_id = a.id
        else
          code = second.origin
          a = code.present? ? Airport.find_by(code: code) : nil
          @return_origin_search_text = a ? "#{a.city} (#{a.country}) - #{a.code} - #{a.name}" : code
          @return_origin_search_id = a&.id
        end

        if (b = second.destination_airport)
          @return_destination_search_text = "#{b.city} (#{b.country}) - #{b.code} - #{b.name}"
          @return_destination_search_id = b.id
        else
          code = second.destination
          b = code.present? ? Airport.find_by(code: code) : nil
          @return_destination_search_text = b ? "#{b.city} (#{b.country}) - #{b.code} - #{b.name}" : code
          @return_destination_search_id = b&.id
        end
      else
        # if params present (when re-rendering after failed save)
        if params_booking
          @return_origin_search_text = params_booking[:return_origin_search]
          @return_origin_search_id = params_booking[:return_origin_airport_id].presence
          @return_destination_search_text = params_booking[:return_destination_search]
          @return_destination_search_id = params_booking[:return_destination_airport_id].presence
        end
      end
    end

    def booking_params
      # Não permitir agency_id por formulário: será definido automaticamente.
      # pax_cpf não é um atributo do model Booking e é lido diretamente de params para lookup.
    # Note: return_* params are intentionally NOT permitted here because they are
    # not attributes on Booking; they are read separately from params[:booking]
    # and used to create/update associated Flight records.
    params.require(:booking).permit(:pnr, :boarding_time, :status, :airline, :total_passengers, :notes, :origin_airport_id, :destination_airport_id, :direct_flight, :origin_time, :destination_time, :duration_minutes, :trip_type, baggage_options: [])
    end

    # If the autocomplete hidden airport ids were not filled (user typed but didn't select),
    # try to resolve airports heuristically from the visible search inputs (origin_search, destination_search,
    # return_origin_search, return_destination_search) so the booking can be associated to airports.
    def resolve_airports_in_params
      return unless params[:booking].is_a?(ActionController::Parameters) || params[:booking].is_a?(Hash)
      pb = params[:booking]

      resolve_field = lambda do |search_key, id_key|
        id = pb[id_key] rescue nil
        # search input may be at top-level params (e.g. origin_search) or nested inside booking
        search_value = (pb[search_key].presence || params[search_key].presence)
        if id.blank? && search_value.present?
          q = search_value.to_s.strip
          # try code exact, then name or city ilike
          airport = Airport.find_by(code: q) || Airport.where('name ILIKE ? OR city ILIKE ?', "%#{q}%", "%#{q}%").first

          # If not found, try to parse the visible search string which often has the
          # form: "City (Country) - CODE - Airport Name" and create the Airport record
          if airport.nil?
            # attempt to extract code using pattern ' - CODE - '
            if m = q.match(/ -\s*([A-Z0-9]{2,6})\s*- /)
              code = m[1].upcase
              # try to extract city and country from start of string like 'City (Country)'
              city = nil
              country = nil
              if c = q.match(/^(.*?)\s*\(([^)]+)\)\s*-\s*#{Regexp.escape(code)}/)
                city = c[1].strip
                country = c[2].strip
              end
              # extract name after ' - CODE - '
              name = nil
              if n = q.match(/-\s*#{Regexp.escape(code)}\s*-\s*(.*)$/)
                name = n[1].strip
              end

              airport = Airport.create_with(name: name, city: city, country: country).find_or_create_by(code: code)
            end
          end

          pb[id_key] = airport.id if airport
        end
      end

      resolve_field.call('origin_search', 'origin_airport_id')
      resolve_field.call('destination_search', 'destination_airport_id')
      resolve_field.call('return_origin_search', 'return_origin_airport_id')
      resolve_field.call('return_destination_search', 'return_destination_airport_id')
    end

    # Create or update the outbound Flight for a booking using booking's origin/destination/time
    def create_outbound_flight(booking, params_booking = nil)
      return unless booking.origin_time || booking.destination_time || booking.origin_airport_id || booking.destination_airport_id
      # Try booking associations first
      origin_code = booking.origin_airport&.code
      destination_code = booking.destination_airport&.code

      # Fallback: try to resolve from params (origin_airport_id or origin_search)
      if origin_code.blank? && params_booking.present?
        begin
          oid = params_booking[:origin_airport_id].presence || params[:origin_search].presence || params_booking[:origin_search].presence
          airport = Airport.find_by(id: oid) if oid.to_s =~ /\A\d+\z/
          airport ||= Airport.find_by(code: oid) if oid.present?
          airport ||= Airport.where('name ILIKE ? OR city ILIKE ?', "%#{oid}%", "%#{oid}%").first if oid.present?
          if airport
            origin_code = airport.code
            booking.update_column(:origin_airport_id, airport.id) if booking.origin_airport_id.blank?
          end
        rescue => e
          Rails.logger.debug "[BookingsController] failed resolving origin from params: #{e.message}"
        end
      end

      if destination_code.blank? && params_booking.present?
        begin
          did = params_booking[:destination_airport_id].presence || params[:destination_search].presence || params_booking[:destination_search].presence
          airport = Airport.find_by(id: did) if did.to_s =~ /\A\d+\z/
          airport ||= Airport.find_by(code: did) if did.present?
          airport ||= Airport.where('name ILIKE ? OR city ILIKE ?', "%#{did}%", "%#{did}%").first if did.present?
          if airport
            destination_code = airport.code
            booking.update_column(:destination_airport_id, airport.id) if booking.destination_airport_id.blank?
          end
        rescue => e
          Rails.logger.debug "[BookingsController] failed resolving destination from params: #{e.message}"
        end
      end
      flight_attrs = {
        booking_id: booking.id,
        origin: origin_code,
        destination: destination_code,
        departure_time: booking.origin_time,
        arrival_time: booking.destination_time,
        airline: booking.airline
      }
      # Use first flight as outbound (update or create)
      flight = booking.flights.order(:id).first
      if flight
        flight.update(flight_attrs)
      else
        booking.flights.create(flight_attrs)
      end
    end

    # Create a return flight using params (expects return_* keys inside params_booking)
    def create_return_flight(booking, params_booking)
      # Params explicitly provided by the form (may be blank if user didn't fill return fields)
      return_origin_id = params_booking[:return_origin_airport_id].presence
      return_destination_id = params_booking[:return_destination_airport_id].presence
      return_origin_time = params_booking[:return_origin_time].presence
      return_destination_time = params_booking[:return_destination_time].presence
      return_airline = params_booking[:return_airline].presence || booking.airline

      # If return airport ids were not provided, default the return origin to the booking's
      # destination, and the return destination to the booking's origin (i.e. invert the outbound)
      if return_origin_id.blank? && booking.destination_airport_id.present?
        return_origin_id = booking.destination_airport_id
      end
      if return_destination_id.blank? && booking.origin_airport_id.present?
        return_destination_id = booking.origin_airport_id
      end

      # determine codes from airport ids if present
      origin_code = return_origin_id.present? ? Airport.find_by(id: return_origin_id)&.code : nil
      destination_code = return_destination_id.present? ? Airport.find_by(id: return_destination_id)&.code : nil

      # If no meaningful return data present, do nothing
      return if origin_code.blank? && destination_code.blank? && return_origin_time.blank? && return_destination_time.blank?

      attrs = {
        booking_id: booking.id,
        origin: origin_code,
        destination: destination_code,
        departure_time: (return_origin_time.present? ? Time.parse(return_origin_time) : nil),
        arrival_time: (return_destination_time.present? ? Time.parse(return_destination_time) : nil),
        airline: return_airline
      }

      # Ensure booking foreign keys set when we resolved ids from booking inverse
      if booking.origin_airport_id.blank? && return_destination_id.present?
        booking.update_column(:origin_airport_id, return_destination_id)
      end
      if booking.destination_airport_id.blank? && return_origin_id.present?
        booking.update_column(:destination_airport_id, return_origin_id)
      end

      # If there is a second flight already, update it; otherwise create new
      existing = booking.flights.order(:id).to_a
      if existing.size >= 2
        existing[1].update(attrs)
      else
        booking.flights.create(attrs)
      end
    rescue ArgumentError
      # ignore parse errors; flight times will be nil
      booking.flights.create(attrs.except(:departure_time, :arrival_time))
    end
end
