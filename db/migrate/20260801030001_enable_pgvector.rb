class EnablePgvector < ActiveRecord::Migration[7.1]
  def change
    enable_extension "vector" if !extension_enabled?("vector")
  end
end
