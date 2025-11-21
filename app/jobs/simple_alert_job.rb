class SimpleAlertJob < ApplicationJob
  queue_as :default

  def perform(booking_id)
    booking = Booking.find_by(id: booking_id)
    return unless booking
    # Lógica simples de alerta (exemplo: criar registro de alerta)
    Alert.create!(
      alert_type: 'Reserva',
      scheduled_time: Time.current,
      status: 'enviado',
      delivery_method: 'sistema',
      message_content: "Alerta automático para reserva #{booking.pnr}",
      booking_id: booking.id
    )
  end
end
