class Agencies::DashboardController < Agencies::ApplicationController
  def index
    # A agência do dashboard é sempre a agência do usuário autenticado
    @agency = current_user&.agency
    unless @agency
      redirect_to new_agency_path, alert: 'Crie ou associe-se a uma agência para acessar o painel.' and return
    end

    # Estatísticas restritas à agência
    @bookings = @agency.bookings.order(created_at: :desc).limit(5)
    @alerts = @agency.alerts.order(created_at: :desc).limit(5)
    @total_bookings = @agency.bookings.count
    @total_alerts = @agency.alerts.count
  end
end
