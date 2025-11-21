module Agencies
  class ApplicationController < ::ApplicationController
    # Todas as ações no namespace agencies exigem usuário autenticado por padrão
    # Antes de redirecionar, definimos uma flash informativa
    prepend_before_action :require_login_flash
    before_action :authenticate_user!
  end
end
