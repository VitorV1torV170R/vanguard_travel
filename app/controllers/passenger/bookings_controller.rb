class Passenger::BookingsController < ApplicationController
  def show
    # Se o usuário é um agente autenticado, permita apenas bookings da agência
    if user_signed_in? && current_user.agency.present?
      @booking = current_user.agency.bookings.find(params[:id])
    else
      # Se veio pelo fluxo de passenger quick_access, verifique a sessão
      if session[:passenger_booking_id].to_i == params[:id].to_i
        @booking = Booking.find(params[:id])
      else
        redirect_to root_path, alert: 'Acesso não autorizado a essa reserva.' and return
      end
    end
  end

  def show_by_pnr
    @booking = Booking.find_by(pnr: params[:pnr].to_s.upcase)
    if @booking
      # se agente autenticado, permita quando a booking pertencer à agência
      if user_signed_in? && current_user.agency.present?
        if @booking.agency_id == current_user.agency.id
          render :show and return
        else
          redirect_to root_path, alert: 'Reserva não encontrada para o localizador informado.' and return
        end
      end

      # se veio via quick_access, validamos sessão
      if session[:passenger_booking_id].to_i == @booking.id
        render :show and return
      end

      redirect_to root_path, alert: 'Acesso não autorizado a essa reserva.'
    else
      redirect_to root_path, alert: 'Reserva não encontrada para o localizador informado.'
    end
  end
end
