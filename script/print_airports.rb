codes = %w[AMS ATH BKK BCN PEK PKX BER BRU BUD EZE CAI CPT MEX SIN DXB DUB FRA HKG IST CGK JNB LIM LIS LHR LGW LAX MAD MIA MXP SVO BOM JFK EWR CDG ORY PRG FCO SFO SCL ICN SYD HND NRT YYZ WAW VIE ZRH]
rows = Airport.where(code: codes).order(:code).pluck(:code, :name, :city, :country)
if rows.empty?
  puts "Nenhum dos códigos especificados foi encontrado na tabela airports."
else
  puts "Encontrados #{rows.size} aeroportos:\n"
  rows.each do |code, name, city, country|
    puts [code, name, city, country].join(' | ')
  end
end
