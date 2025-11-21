class LocalAssetsController < ApplicationController
  # Serve image files from public/images or app/assets/images by name.
  # Accessible at: GET /local_images/<filename>
  # This is a simple fallback to avoid Propshaft / pipeline issues for a few UI icons.
  def show
    # params[:name] may include extension, e.g. "small.png"
    name = params[:name].to_s

    # sanitize: allow only word chars, spaces, hyphens, underscores and dots
    unless name =~ /\A[\w\-\s\.]+\z/
      return head :bad_request
    end

    # Prevent path traversal
    name = File.basename(name)

    public_path = Rails.root.join('public', 'images', name)
    asset_path = Rails.root.join('app', 'assets', 'images', name)

    if File.exist?(public_path)
      send_file public_path, disposition: 'inline'
    elsif File.exist?(asset_path)
      send_file asset_path, disposition: 'inline'
    else
      head :not_found
    end
  end
end
