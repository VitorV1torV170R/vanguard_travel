class AgenciesController < ApplicationController
  # Exigir autenticação para todas as ações deste controller
  # Definimos a flash antes do filtro para mostrar mensagem ao redirecionar
  prepend_before_action :require_login_flash
  before_action :authenticate_user!
  before_action :set_agency, only: [:show, :edit, :update, :invite_user, :remove_user, :transfer_owner]
  # Apenas o owner pode editar/atualizar a agência
  before_action :ensure_owner!, only: [:edit, :update, :remove_user, :transfer_owner]
  # Apenas membros (owner ou sócios) podem visualizar a agência
  before_action :ensure_member_for_show, only: [:show]
  # Membros da agência (owner ou sócios) podem convidar novos sócios
  before_action :ensure_member!, only: [:invite_user]

  def new
    @agency = Agency.new
  end

  def create
    @agency = Agency.new(agency_params)
    # se usuário autenticado, associe automaticamente
    if user_signed_in?
      @agency.user_id = current_user.id
    end

    if @agency.save
      # attach logo if passed via form
      @agency.logo.attach(params[:agency][:logo]) if params.dig(:agency, :logo).present?
      # atualiza o usuário atual para referenciar a agência criada
      if user_signed_in?
        current_user.update(agency: @agency)
      end
  redirect_to agencies_root_path, notice: 'Agência criada — você já pode adicionar reservas e gerenciar alertas no painel.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
  end

  def edit
  end

  # POST /agencies/:id/invite_user
  # Params: { email: 'user@example.com' }
  def invite_user
    email = params[:email].to_s.strip.downcase
    if email.blank?
      redirect_to edit_agency_path(@agency), alert: 'Informe o email do usuário a ser convidado.' and return
    end

    user = User.find_by(email: email)
    unless user
      redirect_to edit_agency_path(@agency), alert: "Usuário com email #{email} não encontrado." and return
    end

    # só permita associar usuários que ainda não pertencem a nenhuma agência
    if user.agency_id.present?
      redirect_to edit_agency_path(@agency), alert: "Usuário #{user.email} já pertence a outra agência." and return
    end

    user.update(agency: @agency)
    user.update(role: 'partner') if user.respond_to?(:role)

    redirect_to edit_agency_path(@agency), notice: "#{user.email} foi associado como sócio da agência."
  end

  # POST /agencies/:id/remove_user
  # Params: { user_id: 123 }
  def remove_user
    uid = params[:user_id].to_i
    user = User.find_by(id: uid)
    unless user && user.agency_id == @agency.id
      redirect_to edit_agency_path(@agency), alert: 'Usuário não encontrado ou não é sócio desta agência.' and return
    end

    # não permita remover o dono da agência
    if user.id == @agency.user_id
      redirect_to edit_agency_path(@agency), alert: 'Não é possível remover o dono da agência.' and return
    end

    # não permita que alguém se remova (current_user não pode se remover)
    if user.id == current_user.id
      redirect_to edit_agency_path(@agency), alert: 'Você não pode se remover da agência.' and return
    end

    # dissociar
    user.update(agency: nil)
    # opcional: limpar role se for partner
    user.update(role: nil) if user.respond_to?(:role)

    redirect_to edit_agency_path(@agency), notice: "#{user.email} removido como sócio da agência."
  end

  # POST /agencies/:id/transfer_owner
  # Params: { user_id: 123 }
  def transfer_owner
    uid = params[:user_id].to_i
    user = User.find_by(id: uid)
    unless user && user.agency_id == @agency.id
      redirect_to edit_agency_path(@agency), alert: 'Usuário não encontrado ou não é sócio desta agência.' and return
    end

    # não permita transferir para si mesmo
    if user.id == current_user.id
      redirect_to edit_agency_path(@agency), alert: 'Você já é o dono da agência.' and return
    end

    previous_owner = @agency.owner

    Agency.transaction do
      @agency.update!(user_id: user.id)
      # ajustar roles se existir coluna role
      if user.respond_to?(:role)
        user.update!(role: 'owner')
        if previous_owner && previous_owner != user && previous_owner.respond_to?(:role)
          previous_owner.update!(role: 'partner')
        end
      end
    end

    Rails.logger.info "[DevDebug] Agency owner transferred: agency_id=#{@agency.id} new_owner_id=#{user.id} prev_owner_id=#{previous_owner&.id}"
    redirect_to edit_agency_path(@agency), notice: "Propriedade transferida para #{user.email}."
  rescue => e
    Rails.logger.error "[DevDebug] Failed to transfer owner: #{e.message}"
    redirect_to edit_agency_path(@agency), alert: 'Falha ao transferir a propriedade.'
  end

  def update
    if @agency.update(agency_params)
      @agency.logo.attach(params[:agency][:logo]) if params.dig(:agency, :logo).present?
      # se o usuário estiver autenticado, assegure que ele esteja associado a essa agência
      if user_signed_in? && current_user.agency != @agency
        current_user.update(agency: @agency)
      end
      # Log para debug: mostra os valores de tema persistidos e associação do usuário
      Rails.logger.info "[DevDebug] Agency updated: "+ @agency.attributes.slice('id','color','foreground_color','background_color','theme_mode').inspect
      Rails.logger.info "[DevDebug] Current user: id=#{current_user&.id} agency_id=#{current_user&.agency_id}"
      redirect_to agencies_root_path, notice: 'Agência atualizada — alterações salvas com sucesso.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_agency
    @agency = Agency.find(params[:id])
  end

  def agency_params
    params.require(:agency).permit(:name, :cnpj, :address, :phone, :email, :logo,
                                   :color, :theme_mode, :foreground_color, :background_color)
  end

  def ensure_owner!
    return if current_user && @agency && current_user.id == @agency.user_id
    redirect_to root_path, alert: 'Apenas o dono da agência pode realizar essa ação.'
  end

  def ensure_member!
    return if current_user && @agency && current_user.agency_id == @agency.id
    redirect_to root_path, alert: 'Apenas um membro da agência pode convidar novos sócios.'
  end

  def ensure_member_for_show
    return if current_user && @agency && current_user.agency_id == @agency.id
    redirect_to root_path, alert: 'Acesso restrito: somente membros desta agência podem visualizar.'
  end
end
