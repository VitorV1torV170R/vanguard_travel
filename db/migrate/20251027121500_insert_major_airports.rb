class InsertMajorAirports < ActiveRecord::Migration[7.0]
  def up
    execute <<~SQL
      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'AMS', 'Schiphol', 'Amsterdã', 'Holanda', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'AMS');

      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'ATH', 'Eleftherios Venizelos', 'Atenas', 'Grécia', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'ATH');

      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'BKK', 'Suvarnabhumi', 'Bangcoc', 'Tailândia', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'BKK');

      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'BCN', 'El Prat', 'Barcelona', 'Espanha', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'BCN');

      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'PEK', 'Capital', 'Beijing/Pequim', 'China', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'PEK');

      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'PKX', 'Daxing', 'Beijing/Pequim', 'China', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'PKX');

      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'BER', 'Brandenburg', 'Berlim', 'Alemanha', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'BER');

      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'BRU', 'Zaventem', 'Bruxelas', 'Bélgica', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'BRU');

      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'BUD', 'Ferenc Liszt', 'Budapeste', 'Hungria', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'BUD');

      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'EZE', 'Ezeiza', 'Buenos Aires', 'Argentina', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'EZE');

      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'CAI', 'Internacional', 'Cairo', 'Egito', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'CAI');

      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'CPT', 'Internacional', 'Cidade do Cabo', 'África do Sul', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'CPT');

      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'MEX', 'Benito Juárez', 'Cidade do México', 'México', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'MEX');

      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'SIN', 'Changi', 'Cingapura', 'Cingapura', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'SIN');

      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'DXB', 'Internacional', 'Dubai', 'Emirados Árabes', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'DXB');

      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'DUB', 'Internacional', 'Dublin', 'Irlanda', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'DUB');

      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'FRA', 'Rhein-Main', 'Frankfurt', 'Alemanha', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'FRA');

      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'HKG', 'Internacional', 'Hong Kong', 'China', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'HKG');

      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'IST', 'Istanbul Airport', 'Istambul', 'Turquia', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'IST');

      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'CGK', 'Soekarno-Hatta', 'Jacarta', 'Indonésia', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'CGK');

      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'JNB', 'O.R. Tambo', 'Joanesburgo', 'África do Sul', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'JNB');

      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'LIM', 'Jorge Chávez', 'Lima', 'Peru', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'LIM');

      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'LIS', 'Humberto Delgado', 'Lisboa', 'Portugal', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'LIS');

      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'LHR', 'Heathrow', 'Londres', 'Reino Unido', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'LHR');

      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'LGW', 'Gatwick', 'Londres', 'Reino Unido', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'LGW');

      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'LAX', 'Internacional', 'Los Angeles', 'EUA', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'LAX');

      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'MAD', 'Barajas', 'Madri', 'Espanha', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'MAD');

      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'MIA', 'Internacional', 'Miami', 'EUA', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'MIA');

      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'MXP', 'Malpensa', 'Milão', 'Itália', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'MXP');

      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'SVO', 'Sheremetyevo', 'Moscou', 'Rússia', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'SVO');

      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'BOM', 'Chhatrapati Shivaji', 'Mumbai', 'Índia', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'BOM');

      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'JFK', 'John F. Kennedy', 'Nova York', 'EUA', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'JFK');

      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'EWR', 'Newark Liberty', 'Nova York', 'EUA', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'EWR');

      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'CDG', 'Charles de Gaulle', 'Paris', 'França', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'CDG');

      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'ORY', 'Orly', 'Paris', 'França', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'ORY');

      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'PRG', 'Václav Havel', 'Praga', 'República Tcheca', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'PRG');

      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'FCO', 'Fiumicino', 'Roma', 'Itália', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'FCO');

      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'SFO', 'Internacional', 'San Francisco', 'EUA', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'SFO');

      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'SCL', 'Arturo Merino Benítez', 'Santiago', 'Chile', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'SCL');

      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'ICN', 'Incheon', 'Seul', 'Coreia do Sul', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'ICN');

      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'SYD', 'Kingsford Smith', 'Sydney', 'Austrália', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'SYD');

      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'HND', 'Haneda', 'Tóquio', 'Japão', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'HND');

      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'NRT', 'Narita', 'Tóquio', 'Japão', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'NRT');

      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'YYZ', 'Pearson', 'Toronto', 'Canadá', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'YYZ');

      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'WAW', 'Chopin', 'Varsóvia', 'Polônia', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'WAW');

      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'VIE', 'Schwechat', 'Viena', 'Áustria', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'VIE');

      INSERT INTO airports (code, name, city, country, created_at, updated_at)
      SELECT 'ZRH', 'Kloten', 'Zurique', 'Suíça', now(), now()
      WHERE NOT EXISTS (SELECT 1 FROM airports WHERE code = 'ZRH');
    SQL
  end

  def down
    execute <<~SQL
      DELETE FROM airports WHERE code IN (
        'AMS','ATH','BKK','BCN','PEK','PKX','BER','BRU','BUD','EZE','CAI','CPT','MEX',
        'SIN','DXB','DUB','FRA','HKG','IST','CGK','JNB','LIM','LIS','LHR','LGW','LAX',
        'MAD','MIA','MXP','SVO','BOM','JFK','EWR','CDG','ORY','PRG','FCO','SFO','SCL',
        'ICN','SYD','HND','NRT','YYZ','WAW','VIE','ZRH'
      );
    SQL
  end
end
