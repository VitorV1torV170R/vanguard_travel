class Agencies::PassengersController < Agencies::ApplicationController
  before_action :set_agency

  def index
    @passengers = @agency.paxes.order(:name)
  end

  def show
    # só encontra passenger dentro da agência do usuário
    @passenger = @agency.paxes.find(params[:id])
  end

  def new
    @passenger = Pax.new
  end

  def create
    # booking_id may be provided to link this passenger to a booking
    booking_id = params.dig(:booking_pax, :booking_id)
    # Build permitted params first so we can inspect the CPF before saving
    permitted = booking_pax_params

    # Normalize CPF (remove non-digits) for existence check scoped to agency
    normalized_cpf = permitted[:cpf].to_s.gsub(/\D/, '')

    if normalized_cpf.present? && Pax.where("agency_id = ? AND regexp_replace(cpf,'\\D','','g') = ?", @agency.id, normalized_cpf).exists?
      # CPF already present for this agency — show validation error to the user
      @passenger = Pax.new(permitted)
      @passenger.agency_id = @agency.id
      Rails.logger.info "[PassengersController#create] CPF duplicate detected for agency=#{@agency.id} cpf=#{normalized_cpf}"
      @passenger.errors.add(:cpf, 'já está cadastrado para esta agência')
      flash.now[:alert] = 'Corrija os erros abaixo.'
      render :new, status: :unprocessable_entity and return
    end

    @passenger = Pax.new(permitted)
    @passenger.agency_id = @agency.id

    if @passenger.save
      if booking_id.present?
        booking = @agency.bookings.find_by(id: booking_id)
        if booking
          booking.booking_paxes.find_or_create_by!(pax_id: @passenger.id, agency_id: @agency.id)
        end
      end
      redirect_to agencies_passengers_path, notice: 'Passageiro criado com sucesso.'
    else
      Rails.logger.info "[PassengersController#create] Failed to save Pax for agency=#{@agency.id} attrs=#{permitted.inspect} errors=#{@passenger.errors.full_messages.join(', ')}"
      flash.now[:alert] = 'Corrija os erros abaixo.'
      render :new, status: :unprocessable_entity
    end
  end

  private

  def set_agency
    # Apenas permita gerenciar passageiros da agência do usuário autenticado
    @agency = current_user&.agency
    unless @agency
      redirect_to new_agency_path, alert: 'Você precisa pertencer a uma agência para gerenciar passageiros.' and return
    end
  end

  def booking_pax_params
    # Compatibility: forms may submit under `:booking_pax` (new) or `:pax` (existing form).
    # Accept either key so the controller works with both form variants.
    raw = params[:booking_pax] || params[:pax] || {}
    # If `raw` is an ActionController::Parameters instance, convert to a Hash first
    # to avoid `with_indifferent_access` being called on a Parameters instance
    # when building a new ActionController::Parameters below.
    raw = raw.to_unsafe_h if raw.respond_to?(:to_unsafe_h)
    # Wrap in Parameters to permit safely
    ActionController::Parameters.new(raw).permit(:name, :cpf, :email, :phone, :notification_pref)
  end
end