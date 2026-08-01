class ProductsController < ApplicationController
  def search
    @query = params[:q] || ""
    @search_mode = params[:mode] || "keyword"
    @results = []
    @query_info = {}
    @categories = Product.distinct.pluck(:category).sort
    @selected_category = params[:category]

    if @query.present?
      case @search_mode
      when "vector"
        @results = vector_search.to_a
        @query_info[:mode] = "ベクトル検索（コサイン類似度）"
      when "hybrid"
        @results = hybrid_search.to_a
        @query_info[:mode] = "ハイブリッド検索"
      else
        @results = keyword_search
        @query_info[:mode] = "キーワード検索（LIKE検索）"
      end
    end

    @query_info[:count] = @results.length
  end

  private

  def keyword_search
    filters = {
      category: params[:category],
      min_price: params[:min_price],
      max_price: params[:max_price]
    }.compact

    results = Product.keyword_search(@query, filters)
    results
  end

  def vector_search
    results = Product.vector_search(@query, 10)
    results = results.where(category: @selected_category) if @selected_category.present?
    results
  end

  def hybrid_search
    keyword_results = keyword_search.pluck(:id)
    vector_results = vector_search.pluck(:id)

    combined_ids = (keyword_results + vector_results).uniq
    Product.where(id: combined_ids).order_by_ids(combined_ids)
  end
end
