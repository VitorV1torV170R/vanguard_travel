class Passenger::SessionsController < ApplicationController
  protect_from_forgery with: :exception
  before_action :set_agency_from_param, only: [:access]

  def access
    # mostra formulário para CPF + Localizador
  end

  def quick_access
    cpf = params[:cpf].to_s.strip.gsub(/\D/, "")
    pnr = params[:pnr].to_s.strip.upcase

    # Agora os dados do passageiro ficam em Paxe(s). Procuramos o pax por CPF
    pax = Pax.find_by(cpf: cpf)

    booking = nil
    booking_pax_record = nil
    if pax.present?
      booking = Booking.joins(:booking_paxes).find_by(pnr: pnr, booking_paxes: { pax_id: pax.id })
      booking_pax_record = booking&.booking_paxes&.find_by(pax_id: pax.id)
    end

    if pax && booking && booking_pax_record
      # Marcar sessão para permitir acesso temporário ao booking (autenticação por CPF+PNR)
      session[:passenger_booking_id] = booking.id
      session[:passenger_booking_pax_id] = booking_pax_record.id
      redirect_to passenger_booking_path(booking), notice: "Acesso concedido à reserva."
    else
      flash[:alert] = "Reserva não encontrada para o CPF e Localizador informados."
      redirect_to root_path
    end
  end

  private

  # Permite que visitantes não autenticados indiquem a agência via query-string,
  # por exemplo: /passenger/access?agency=vtravel  (ou ?agency=123 para id numérico)
  # Permite que visitantes não autenticados indiquem a agência via query-string,
  # por exemplo: /passenger/access?agency=V Travel
  # Preferimos buscar pela coluna `name` (case-insensitive). Se não encontrar
  # por igualdade direta, tentamos um fallback que remove espaços para aceitar
  # entradas como "vtravel" quando o nome for "V Travel".
  def set_agency_from_param
    return if user_signed_in?

    param = params[:agency].to_s.strip
    return if param.blank?

    normalized = param.downcase

    # tentativa 1: match exato case-insensitive
    agency = Agency.where('lower(name) = ?', normalized).first

    # tentativa 2: fallback removendo espaços (aceita 'vtravel' vs 'V Travel')
    if agency.nil?
      compact = normalized.gsub(/\s+/, '')
      agency = Agency.all.find { |a| a.name.to_s.downcase.gsub(/\s+/, '') == compact }
    end

    if agency
      session[:passenger_agency_id] = agency.id
      @current_agency = agency
    end
  end
end
