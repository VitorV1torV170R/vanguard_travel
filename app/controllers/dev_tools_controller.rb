class DevToolsController < ActionController::Base
  # Apenas para desenvolvimento local: mostra os principais atributos de tema
  protect_from_forgery with: :null_session

  def theme_info
    agency = Agency.first
    user = User.first
    render plain: {
      agency: agency ? agency.slice('id','name','color','foreground_color','background_color','theme_mode') : nil,
      user: user ? user.slice('id','email','agency_id') : nil
    }.inspect
  end
end
