Product.delete_all

products_data = [
  # 衣類
  { name: "革靴", category: "衣類", description: "高級イタリアンレザーを使用した本格的な革靴。つま先のシャープなデザインが特徴。", price: 15000, stock: 25 },
  { name: "レザーシューズ", category: "衣類", description: "本物の牛革素材で作られたカジュアルなレザーシューズ。快適な履き心地が自慢。", price: 12000, stock: 30 },
  { name: "スニーカー", category: "衣類", description: "軽くて通気性の良いスニーカー。日常使いに最適なカジュアルシューズです。", price: 8000, stock: 50 },
  { name: "ジーンズ", category: "衣類", description: "丈夫でおしゃれなデニムパンツ。どんなコーディネートにも合わせやすい。", price: 6000, stock: 40 },
  { name: "ウールコート", category: "衣類", description: "高級ウール混紡の上質なコート。冬の必需品として活躍します。", price: 25000, stock: 15 },
  { name: "Tシャツ", category: "衣類", description: "綿100%の柔らかいTシャツ。毎日着たくなる快適さです。", price: 3000, stock: 100 },

  # 家電
  { name: "スマートフォン", category: "家電", description: "最新型のスマートフォン。高性能プロセッサと美しいディスプレイを搭載。", price: 120000, stock: 20 },
  { name: "ワイヤレスイヤホン", category: "家電", description: "ノイズキャンセリング機能付きのワイヤレスイヤホン。クリアな音声通話が可能。", price: 15000, stock: 35 },
  { name: "タブレット", category: "家電", description: "大画面タブレット。作業や動画視聴に最適です。", price: 80000, stock: 18 },
  { name: "スマートウォッチ", category: "家電", description: "健康管理機能搭載のスマートウォッチ。毎日の活動量をトラッキング。", price: 35000, stock: 25 },
  { name: "ノートパソコン", category: "家電", description: "高性能なノートパソコン。出張や在宅勤務に最適。", price: 180000, stock: 12 },

  # キッチン用品
  { name: "フライパン", category: "キッチン用品", description: "耐久性の高いセラミック加工のフライパン。焦げ付きにくく、お手入れ簡単。", price: 4500, stock: 60 },
  { name: "包丁", category: "キッチン用品", description: "切れ味抜群のステンレス包丁。プロの料理人も愛用する品質。", price: 8000, stock: 40 },
  { name: "調理器具セット", category: "キッチン用品", description: "毎日の料理に必要な調理器具が全てそろったセット。収納に便利。", price: 12000, stock: 30 },
  { name: "ミキサー", category: "キッチン用品", description: "スムージーやスープ作りに最適な高速ミキサー。静音設計。", price: 8000, stock: 20 },
  { name: "コーヒーメーカー", category: "キッチン用品", description: "本格的なコーヒーが淹れられる自動コーヒーメーカー。毎朝の楽しみに。", price: 6500, stock: 25 },

  # インテリア
  { name: "スタンディングランプ", category: "インテリア", description: "モダンデザインのスタンディングランプ。部屋を明るく演出。", price: 7000, stock: 15 },
  { name: "クッション", category: "インテリア", description: "柔らかくて気持ちの良いクッション。ソファとの相性抜群。", price: 2500, stock: 50 },
  { name: "ラグマット", category: "インテリア", description: "床を暖かく彩るラグマット。様々なお部屋に合わせられます。", price: 15000, stock: 20 },
  { name: "サイドテーブル", category: "インテリア", description: "省スペースながら収納力抜群のサイドテーブル。", price: 9000, stock: 18 },

  # スポーツ・レジャー
  { name: "ヨガマット", category: "スポーツ・レジャー", description: "滑りにくくクッション性に優れたヨガマット。ホームエクササイズに最適。", price: 3500, stock: 40 },
  { name: "ダンベル", category: "スポーツ・レジャー", description: "調整可能な重さのダンベル。自宅でのトレーニングに活躍。", price: 5000, stock: 35 },
  { name: "テント", category: "スポーツ・レジャー", description: "キャンプに最適なテント。設営が簡単で、軽量です。", price: 18000, stock: 10 },
  { name: "バックパック", category: "スポーツ・レジャー", description: "登山やトレッキングに適した大容量バックパック。背負い心地抜群。", price: 12000, stock: 22 },
]

products_data.each do |data|
  Product.find_or_create_by!(name: data[:name], category: data[:category]) do |product|
    product.description = data[:description]
    product.price = data[:price]
    product.stock = data[:stock]
  end
end

puts "✅ #{Product.count} 件の商品データを作成しました！"
