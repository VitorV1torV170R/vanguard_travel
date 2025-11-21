class AirlinesController < ApplicationController
  before_action :set_airline, only: %i[show edit update destroy]

  def index
    @airlines = Airline.order(:name)
  end

  def show; end

  def new
    @airline = Airline.new
  end

  def create
    @airline = Airline.new(airline_params)
    if @airline.save
      redirect_to @airline, notice: 'Airline criada com sucesso.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @airline.update(airline_params)
      redirect_to @airline, notice: 'Airline atualizada com sucesso.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @airline.destroy
    redirect_to airlines_path, notice: 'Airline excluída.'
  end

  private

  def set_airline
    @airline = Airline.find(params[:id])
  end

  def airline_params
    params.require(:airline).permit(:name, :company, :codigo_iata, :logo)
  end
end
