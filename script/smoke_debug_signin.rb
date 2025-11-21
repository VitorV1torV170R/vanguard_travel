s = ActionDispatch::Integration::Session.new(Rails.application)
s.host! 'www.example.com'
s.get '/users/sign_in'
puts "GET status=#{s.response.status}"
token = s.response.body.match(/name=\"authenticity_token\" value=\"([^\"]+)\"/)[1]
puts "token_len=#{token.length}"
s.post '/users/sign_in', params: { authenticity_token: token, user: { email: 'smoke_owner@example.com', password: 'password' } }
puts "POST status=#{s.response.status}"
puts "Location: #{s.response.location}"
puts "Headers: #{s.response.headers.select{|k,_| k =~ /set-cookie|location/i}.inspect}"
puts "Body snippet:\n#{s.response.body[0..400]}"
