class Agency < ApplicationRecord
	has_many :users
	# Owner da agência (usuário que a criou)
	belongs_to :owner, class_name: 'User', foreign_key: 'user_id', optional: true
	has_many :bookings
	has_many :booking_paxes
	# relação direta com Paxes (passageiros) — cada Pax guarda `agency_id`
	has_many :paxes, class_name: 'Pax', foreign_key: 'agency_id', dependent: :nullify
  # Alertas ligados a bookings desta agência
  has_many :alerts, through: :bookings

	# Compatibilidade: algumas views esperam um campo `description`.
	# Retornamos o endereço como descrição padrão. Se futuramente desejar
	# um campo separado, podemos adicionar uma coluna `description`.
	def description
		self.address
	end

	# Logo da agência (Active Storage)
	has_one_attached :logo

	# Theme: modo e cores (foreground / background)
	VALID_HEX_COLOR = /\A#(?:(?:[A-Fa-f0-9]{3}){1,2})\z/
	validates :foreground_color, presence: true, format: { with: VALID_HEX_COLOR, message: 'deve ser um código hex, ex: #RRGGBB' }
	validates :background_color, presence: true, format: { with: VALID_HEX_COLOR, message: 'deve ser um código hex, ex: #RRGGBB' }
	validates :theme_mode, presence: true, inclusion: { in: %w[light dark] }

	def light?
		self.theme_mode == 'light'
	end

	def dark?
		self.theme_mode == 'dark'
	end
end
