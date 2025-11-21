class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  before_action :configure_permitted_parameters, if: :devise_controller?

  # Define uma flash padrão usada quando redirecionamos usuários não autenticados
  def require_login_flash
    # Só setar a mensagem quando o usuário NÃO estiver autenticado
    flash[:alert] ||= 'Faça login para acessar essa área.' unless user_signed_in?
  end

  # Retorna a agência corrente para uso nas views (prioriza agência do usuário autenticado)
  def current_agency
    return @current_agency if defined?(@current_agency)
    # Prioriza a agência do usuário autenticado.
    if user_signed_in? && current_user.agency.present?
      @current_agency = current_user.agency
    else
      # Para páginas públicas (ex.: passenger access) permitimos que um visitante
      # selecione uma agência via query-string ou sessão. Isso evita fallback para
      # Agency.first e mantém controle explícito do que é mostrado.
      if session[:passenger_agency_id].present?
        @current_agency = Agency.find_by(id: session[:passenger_agency_id])
      else
        @current_agency = nil
      end
    end
  end
  helper_method :current_agency

  # Expose theme values for views/layout
  def theme_values
    agency = current_agency
    {
      primary: (agency&.color.presence || '#008060'),
      foreground: (agency&.foreground_color.presence || '#1f2937'),
      background: (agency&.background_color.presence || '#ffffff'),
      mode: (agency&.theme_mode.presence || 'light')
    }
  end
  helper_method :theme_values

  protected
  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [:name, :role, :agency_id])
    devise_parameter_sanitizer.permit(:account_update, keys: [:name, :role, :agency_id])
  end
 
  # Após logout, redirecionar para a tela de login
  def after_sign_out_path_for(resource_or_scope)
    new_user_session_path
  end
end
