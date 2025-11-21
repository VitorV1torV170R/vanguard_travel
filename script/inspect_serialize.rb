u = User.find_by(email: 'smoke_owner@example.com') || User.create!(email: 'smoke_owner@example.com', password: 'password', password_confirmation: 'password')
puts "user id=#{u.id}"
if User.respond_to?(:serialize_into_session)
  p User.serialize_into_session(u)
else
  puts 'serialize_into_session not defined on User'
end
