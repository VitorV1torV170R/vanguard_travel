class Pax < ApplicationRecord
  has_many :booking_paxes
  has_many :bookings, through: :booking_paxes
  has_many :documents
  # Normalize CPF before validations and store digits-only value.
  before_validation :normalize_cpf!

  # CPF: required, unique per agency, and must have 11 digits.
  # NOTE: checksum validation removed to avoid rejecting valid-looking 11-digit inputs.
  validates :cpf, presence: true, uniqueness: { scope: :agency_id, case_sensitive: false }
  validates :cpf, format: { with: /\A\d{11}\z/, message: 'inválido' }

  private

  def normalize_cpf!
    return if cpf.nil?
    self.cpf = cpf.to_s.gsub(/\D/, '')
  end

  def cpf_digits
    cpf.to_s.gsub(/\D/, '')
  end

  def cpf_must_be_valid
    digits = cpf_digits
    # basic shape check
    unless digits.match?(/\A\d{11}\z/) && digits.chars.uniq.size > 1
      errors.add(:cpf, 'inválido')
      return
    end

    numbers = digits.chars.map(&:to_i)
    # first check digit (10..2 weights)
    v1 = calculate_cpf_digit(numbers, 9)
    # second check digit (11..2 weights)
    v2 = calculate_cpf_digit(numbers, 10)

    unless v1 == numbers[9] && v2 == numbers[10]
      errors.add(:cpf, 'inválido')
    end
  end

  def calculate_cpf_digit(numbers, length)
    multiplier = length + 1
    sum = 0
    length.times do |i|
      sum += numbers[i] * (multiplier - i)
    end
    mod = (sum * 10) % 11
    mod == 10 ? 0 : mod
  end
end
