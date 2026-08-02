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

    # カテゴリー別・より厳密なキーワードマッピング
    keyword_mappings = {
      # 靴・フットウェア関連（強い関連性）
      /靴|シューズ|ブーツ|ローファー|スニーカー|レザーシューズ/ => (0..100).to_a,
      # 衣料品全般
      /ジーンズ|パンツ|シャツ|Tシャツ|コート|ウール|衣料|衣類|服/ => (100..200).to_a,
      # スマートデバイス（電子機器）
      /スマート|フォン|タブレット|パソコン|イヤホン|ウォッチ/ => (200..300).to_a,
      # キッチン用品・調理器具
      /フライパン|包丁|調理|ミキサー|コーヒー|調理器具/ => (300..400).to_a,
      # インテリア・家具
      /ラグ|クッション|ランプ|テーブル|スタンディング/ => (400..500).to_a,
      # スポーツ・フィットネス
      /ヨガ|ダンベル|テント|バックパック|トレーニング|登山/ => (500..600).to_a,
    }

    # テキストに含まれるキーワードに対応する次元で値を設定
    # より強い値を設定して、カテゴリー間の区別を明確にする
    matched_dimensions = Set.new
    keyword_mappings.each do |pattern, dimensions|
      if text.match?(pattern)
        dimensions.each do |dim|
          embedding[dim] = 0.9  # より高い値で強い関連性を示す
          matched_dimensions.add(dim)
        end
      end
    end

    # テキストのハッシュから追加のノイズを生成（一意性を確保）
    seed = text.hash.abs % (2**31)
    prng = Random.new(seed)

    # マッチした次元のみにノイズを追加（0.05以下の小さいノイズ）
    matched_dimensions.each { |dim| embedding[dim] += prng.rand(-0.05..0.05) }

    # マッチしなかった次元には非常に小さい値を設定（ノイズのみ）
    (0...EMBEDDING_DIMENSIONS).each do |i|
      embedding[i] += prng.rand(-0.02..0.02) unless matched_dimensions.include?(i)
    end

    # ベクトルを正規化（コサイン類似度の計算用）
    norm = Math.sqrt(embedding.sum { |v| v * v })
    norm > 0 ? embedding.map { |v| v / norm } : embedding
  end
end
