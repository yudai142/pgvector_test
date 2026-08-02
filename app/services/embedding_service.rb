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
    # 意味的な関連性を持つダミー埋め込み生成
    embedding = Array.new(EMBEDDING_DIMENSIONS, 0.0)

    # キーワードマッピング：意味的に関連したキーワードは同じ次元で大きな値を持つ
    keyword_mappings = {
      # 靴・シューズ関連
      /靴|シューズ|シューズ|ローファー|ブーツ|スニーカー/ => (0..50).to_a,
      # 衣類全般
      /ジーンズ|パンツ|シャツ|Tシャツ|コート|ウール/ => (50..100).to_a,
      # 電子機器
      /スマート|フォン|タブレット|パソコン|イヤホン|ウォッチ/ => (100..150).to_a,
      # キッチン用品
      /フライパン|包丁|調理|ミキサー|コーヒー|料理/ => (150..200).to_a,
      # インテリア・家具
      /ラグ|クッション|ランプ|テーブル|家具|部屋/ => (200..250).to_a,
      # スポーツ・レジャー
      /ヨガ|ダンベル|テント|バック|トレーニング|登山/ => (250..300).to_a,
      # 素材・質感
      /レザー|本革|ウール|綿|セラミック|ステンレス/ => (300..350).to_a,
      # 機能性
      /高性能|耐久|快適|軽量|高級|便利/ => (350..400).to_a,
    }

    # テキストに含まれるキーワードに対応する次元で値を設定
    keyword_mappings.each do |pattern, dimensions|
      if text.match?(pattern)
        dimensions.each { |dim| embedding[dim] = 0.8 + rand(-0.2..0.2) }
      end
    end

    # テキストのハッシュから追加のノイズを生成（一意性を確保）
    seed = text.hash.abs % (2**31)
    prng = Random.new(seed)

    # すべての次元にわずかなノイズを追加
    embedding.map! { |val| val + prng.rand(-0.1..0.1) }

    # ベクトルを正規化（コサイン類似度の計算用）
    norm = Math.sqrt(embedding.sum { |v| v * v })
    norm > 0 ? embedding.map { |v| v / norm } : embedding
  end
end
