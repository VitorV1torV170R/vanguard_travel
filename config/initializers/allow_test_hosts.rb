# Allow common local hosts for integration smoke tests and developer convenience
Rails.application.config.hosts << 'www.example.com' unless Rails.application.config.hosts.include?('www.example.com')
Rails.application.config.hosts << 'localhost' unless Rails.application.config.hosts.include?('localhost')
Rails.application.config.hosts << '127.0.0.1' unless Rails.application.config.hosts.include?('127.0.0.1')
