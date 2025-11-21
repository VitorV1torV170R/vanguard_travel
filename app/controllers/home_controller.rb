class HomeController < ApplicationController
  def index
    # Se não houver nenhuma agência criada na aplicação, encaminhe para a criação
    if Agency.count == 0
      return redirect_to new_agency_path
    end

    # Determine a agência a ser exibida na homepage.
    # - Se o usuário estiver autenticado, exiba apenas a sua própria agência (pode ser nil).
    # - Para visitantes não autenticados, use `current_agency` (sessão/query) ou `Agency.first`.
    # Isso garante que um usuário recém-criado sem agência veja o painel em branco.
    @agency = if user_signed_in?
                current_user.agency
              else
                current_agency || Agency.first
              end
  end
end
