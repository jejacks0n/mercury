  def update
    if params.dig(:mercury, :content).present?
      # Iterate over each region's submitted data. The hash yields |request_id, request_data|
      params[:mercury][:content].each do |request_id, request_data|
        # Skip any malformed entries
        next unless request_data.is_a?(Hash)

        # Find or create the MercuryContent record for this region
        content = MercuryContent.where(name: request_id, type: request_data['type']).first_or_create!

        # Move any request_data payload into the expected :settings key
        request_data[:settings] = request_data.delete('request_data')

        # Extract snippets payload and merge it with any existing snippets to avoid overwriting
        snippets = request_data.delete('snippets')
        content.update_attributes(request_data)

        if snippets.present?
          merged = (content.snippets || {}).deep_merge(snippets)
          content.update_attribute(:snippets, merged)
        end
      end
    end

    render plain: "" # return for mercury
  end