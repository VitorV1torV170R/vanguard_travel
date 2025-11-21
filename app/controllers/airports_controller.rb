class AirportsController < ApplicationController
  # Public JSON endpoint to search airports for autocomplete
  def search
    q = params[:q].to_s.strip
    if q.blank?
      render json: [] and return
    end

    # search code, name, city, country (case-insensitive)
    pattern = "%" + q.downcase + "%"
    airports = Airport.where("LOWER(code) LIKE ? OR LOWER(name) LIKE ? OR LOWER(city) LIKE ? OR LOWER(country) LIKE ?", pattern, pattern, pattern, pattern)
                      .limit(20)

    results = airports.map do |a|
      {
        id: a.id,
        code: a.code,
        name: a.name,
        city: a.city,
        country: a.country,
        display: "#{a.city} (#{a.country}) - #{a.code} - #{a.name}"
      }
    end

    render json: results
  end
end
