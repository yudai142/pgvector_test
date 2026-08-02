class Product < ApplicationRecord
  has_neighbors :embedding

  validates :name, :description, :category, presence: true
  validates :price, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :stock, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  before_save :generate_embedding, if: :description_changed?

  def self.keyword_search(query, filters = {})
    results = where("name ILIKE ? OR description ILIKE ?", "%#{query}%", "%#{query}%")
    results = results.where(category: filters[:category]) if filters[:category].present?
    results = results.where("price >= ? AND price <= ?", filters[:min_price], filters[:max_price]) if filters[:min_price].present? && filters[:max_price].present?
    results
  end

  def self.vector_search(query, limit = 10, category = nil)
    embedding = EmbeddingService.generate(query)
    embedding_str = "[#{embedding.join(',')}]"

    results = where.not(embedding: nil)
      .select(Arel.sql("products.*, embedding <=> '#{embedding_str}'::vector AS distance"))
      .where(Arel.sql("(embedding <=> '#{embedding_str}'::vector) < 1.0"))
      .order(Arel.sql("embedding <=> '#{embedding_str}'::vector"))

    results = results.where(category: category) if category.present?
    results.limit(limit)
  end

  private

  def generate_embedding
    if embedding.nil? || description_changed?
      self.embedding = EmbeddingService.generate(description)
    end
  end
end
