class AbacusServices
  include HTTParty
  base_uri "https://routellm.abacus.ai/v1/"
  default_timeout 300

  def initialize
    @api_key = Rails.application.credentials.dig(:abacus, :api_key)
  end

  def chat(prompt, model: "route-llm")
    response = self.class.post("/chat/completions",
      headers: {
        "authorization" => "Bearer #{@api_key}",
        "Content-Type" => "application/json"
      },
      body: {
        model: model,
        messages: [ { role: "user", content: prompt } ]
      }.to_json,
      timeout: 300
    )
    # ✅ Debug detalhado
    Rails.logger.info "=" * 50
    Rails.logger.info "Response Code: #{response.code}"
    Rails.logger.info "Response Headers: #{response.headers.inspect}"
    Rails.logger.info "Response Body: #{response.body}"
    Rails.logger.info "Parsed Response: #{response.parsed_response.inspect}"
    Rails.logger.info "=" * 50

    if response.success?
      parsed = response.parsed_response

      # Tente diferentes formatos
      content = parsed["response"] ||
                parsed["text"] ||
                parsed.dig("choices", 0, "message", "content") ||
                parsed.dig("content")

      if content
        content
      else
        raise "Formato de resposta desconhecido: #{parsed.inspect}"
      end
    else
      error_msg = response.parsed_response.inspect
      Rails.logger.error "Erro completo na API: #{error_msg}"
      raise "Erro API (#{response.code}): #{error_msg}"
    end
  rescue Net::ReadTimeout
    raise "Timeout: A geração de conteúdo demorou muito."
  end
end
