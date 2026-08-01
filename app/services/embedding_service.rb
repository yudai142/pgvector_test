class EmbeddingService
  EMBEDDING_MODEL = "text-embedding-3-small"
  EMBEDDING_DIMENSIONS = 1536

  def self.generate(text)
    if ENV["OPENAI_API_KEY"].present?
      generate_with_openai(text)
    else
      generate_dummy_embedding(text)
    end
  end

  private

  def self.generate_with_openai(text)
    client = OpenAI::Client.new(access_token: ENV["OPENAI_API_KEY"])
    response = client.embeddings(
      model: EMBEDDING_MODEL,
      input: text
    )
    response.dig("data", 0, "embedding")
  rescue StandardError => e
    Rails.logger.warn("OpenAI API error: #{e.message}, falling back to dummy embedding")
    generate_dummy_embedding(text)
  end

  def self.generate_dummy_embedding(text)
    # ダミー埋め込み生成：テキストのハッシュから疑似乱数シードを生成
    seed = text.hash.abs % (2**31)
    prng = Random.new(seed)
    Array.new(EMBEDDING_DIMENSIONS) { prng.rand(-1.0..1.0) }
  end
end
