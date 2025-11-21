module ApplicationHelper
	# Formata duração em minutos para "Xh Ym" ou "N min"
	def format_duration(minutes)
		return nil if minutes.nil?
		m = minutes.to_i
		h = m / 60
		mm = m % 60
		if h > 0
			# Se não houver minutos remanescentes, exibe apenas horas (ex: "8h").
			return "#{h}h" if mm == 0
			"#{h}h #{mm}m"
		else
			"#{mm} min"
		end
	end

		# Human readable baggage options
		def format_baggage(opts)
			return '-' if opts.blank?
			map = { 'small' => 'Pequena', 'medium' => 'Média', 'large' => 'Grande' }
			Array(opts).map { |o| map[o.to_s] || o.to_s.humanize }.join(', ')
		end

		# Formata tipo de viagem para PT-BR
		def format_trip_type(value)
			case value.to_s
			when 'one_way'
				'Ida'
			when 'return'
				'Volta'
			when 'round_trip'
				'Ida e volta'
			else
				'-'
			end
		end

		# Check if an image file exists in app/assets/images with one of the extensions
		def find_asset_image(filename_base)
			# Return a public-ready path (prefer files in public/images so we avoid asset-pipeline resolution).
			exts = %w[svg png jpg jpeg]
			# generate variants: as-is, replace spaces with -, try both - and _ interchangeably
			variants = [filename_base]
			variants << filename_base.tr(' ', '-') unless filename_base.include?('-')
			variants << filename_base.tr('-', '_') unless filename_base.include?('_')
			variants << filename_base.tr('_', '-') unless filename_base.include?('-')
			variants = variants.uniq

			# 1) Prefer public/images (served directly)
			variants.each do |base|
				exts.each do |ext|
				pub = Rails.root.join('public', 'images', "#{base}.#{ext}")
				return "/images/#{base}.#{ext}" if File.exist?(pub)
			end
			end

			# 2) Fallback to app/assets/images (return /assets/ path so image_tag won't ask Propshaft to resolve a logical asset)
			variants.each do |base|
				exts.each do |ext|
				candidate = Rails.root.join('app','assets','images', "#{base}.#{ext}")
				# If the file exists in app/assets/images, serve it through a lightweight controller
				# route (`/local_images/<name>`) to avoid Propshaft resolution issues in some environments.
				return "/local_images/#{base}.#{ext}" if File.exist?(candidate)
			end
			end

			nil
		end
end
