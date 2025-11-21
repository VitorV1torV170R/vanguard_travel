class Passenger::DocumentsController < ApplicationController
  before_action :set_booking_pax
  before_action :set_document, only: [:show, :destroy]

  def new
    @document = @booking_pax.documents.new
  end

  def create
    @document = @booking_pax.documents.new(document_params)
    if @document.save
      # redirect to the booking page for this booking_pax
      redirect_to passenger_booking_path(@booking_pax.booking), notice: 'Documento enviado com sucesso.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
  end

  def destroy
    @document.destroy
    redirect_to passenger_booking_path(@booking_pax.booking), notice: 'Documento excluído.'
  end

  private
    def set_booking_pax
      # se user autenticado e pertence a uma agência, só permita booking_pax da agência
      if user_signed_in? && current_user.agency.present?
        @booking_pax = current_user.agency.booking_paxes.find(params[:booking_pax_id])
      else
        # permite acesso via quick_access (session) para passenger
        if session[:passenger_booking_pax_id].to_i == params[:booking_pax_id].to_i
          @booking_pax = BookingPax.find(params[:booking_pax_id])
        else
          redirect_to root_path, alert: 'Acesso não autorizado.' and return
        end
      end
    end

    def set_document
      @document = @booking_pax.documents.find(params[:id])
    end

    def document_params
      params.require(:document).permit(:document_type, :file)
    end
end
