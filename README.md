# pgVector デモ：DB検索 vs ベクトルDB検索

このプロジェクトは、Ruby on Rails 7で**従来のDB検索**と**ベクトルDB検索**の違いを体感できる教育用デモアプリケーションです。

## 概要

### 2つの検索方式を比較できます

1. **キーワード検索（従来のDB検索）**
   - SQLの`LIKE`/`ILIKE`を使用した部分一致検索
   - 商品名や説明文から完全一致・部分一致で検索
   - **例**："革" と検索すると "革靴" のみヒット

2. **ベクトル検索（意味的類似度検索）**
   - テキストを埋め込みベクトル化し、コサイン類似度で検索
   - テキストの**意味**を理解して類似商品を検索
   - **例**："革靴" と検索すると "レザーシューズ"も一緒にヒット

3. **ハイブリッド検索**
   - 両方の検索結果を組み合わせた検索

## 技術構成

- **Ruby on Rails 7.1.6**
- **PostgreSQL 16** + **pgvector**拡張
- **neighbor** gem：ベクトル検索ライブラリ
- **ruby-openai** gem：OpenAI API クライアント
- **Docker & Docker Compose**：環境構築

## 埋め込み生成について

### OpenAI API を使用する場合

- モデル：`text-embedding-3-small`（1536次元）
- 環境変数 `OPENAI_API_KEY` にAPIキーを設定してください
- 自動で各商品の説明文がベクトル化されます

### ダミー埋め込み（フォールバック）

- APIキーがない場合は、自動的にダミーのランダムベクトルを生成
- テキストのハッシュ値をシードとした決定的な疑似乱数で生成
- デモンストレーション目的ではこれで十分です

## セットアップ方法

### 前提条件
- Docker & Docker Compose がインストール済み

### 手順

```bash
# 1. リポジトリをクローン（済み）
cd pgvector_test

# 2. Docker コンテナをビルド・起動
docker-compose up -d

# 3. ブラウザでアクセス
# http://localhost:3000
```

初回実行時は以下が自動実行されます：
- Rails アプリケーションの初期化
- PostgreSQL との接続確認
- pgvector 拡張の有効化
- データベースの作成・マイグレーション
- 24件のダミー商品データの投入

### 環境変数設定（オプション）

OpenAI API を使用する場合：

```bash
export OPENAI_API_KEY="sk-..."
docker-compose up -d
```

## 使い方

### 1. キーワード検索モード

1. 検索ページを開く
2. 「キーワード検索」を選択
3. クエリを入力（例："革"）
4. 検索ボタンをクリック
5. **説明文に "革" という文字列が含まれている商品のみが表示されます**

### 2. ベクトル検索モード

1. 検索ページを開く
2. 「ベクトル検索」を選択
3. クエリを入力（例："革靴"）
4. 検索ボタンをクリック
5. **"レザーシューズ" など、意味が類似した商品も表示されます**

### 3. その他の機能

- **カテゴリフィルタ**：特定の商品カテゴリに絞り込み（キーワード検索のみ対応）
- **価格範囲フィルタ**：指定された価格帯の商品に絞り込み（キーワード検索のみ対応）
- **ハイブリッド検索**：キーワード検索とベクトル検索を組み合わせた結果を表示

## データベース構造

### Products テーブル

```sql
CREATE TABLE products (
  id BIGINT PRIMARY KEY,
  name VARCHAR,              -- 商品名
  description TEXT,          -- 商品説明（これがベクトル化される）
  category VARCHAR,          -- カテゴリ
  price DECIMAL,             -- 価格
  stock INTEGER,             -- 在庫数
  embedding VECTOR(1536),    -- テキスト埋め込みベクトル
  created_at TIMESTAMP,
  updated_at TIMESTAMP
);
```

## キーワード検索 vs ベクトル検索：実例

### 検索クエリ："革靴"

#### キーワード検索の結果
```
✓ 革靴
  （理由：名前に "革靴" が完全一致）
```

#### ベクトル検索の結果
```
✓ 革靴      （最も似てる）
✓ レザーシューズ （"革" と "靴" の意味が類似）
✓ スニーカー    （靴カテゴリ）
```

### 検索クエリ："上質なコート"

#### キーワード検索の結果
```
✓ ウールコート
  （理由："コート" が説明文に含まれている）
```

#### ベクトル検索の結果
```
✓ ウールコート  （最も似てる）
✓ スニーカー    （"快適性" に関する意味が類似）
✓ Tシャツ      （衣類で上質さが関連）
```

## サンプルデータ

プロジェクトには24件の商品が用意されています：

- **衣類**（6件）：革靴、レザーシューズ、スニーカー、ジーンズ、ウールコート、Tシャツ
- **家電**（5件）：スマートフォン、ワイヤレスイヤホン、タブレット、スマートウォッチ、ノートパソコン
- **キッチン用品**（5件）：フライパン、包丁、調理器具セット、ミキサー、コーヒーメーカー
- **インテリア**（4件）：スタンディングランプ、クッション、ラグマット、サイドテーブル
- **スポーツ・レジャー**（4件）：ヨガマット、ダンベル、テント、バックパック

## pgvector について

### pgvector拡張とは

PostgreSQL の拡張機能で、**ベクトル型のデータ型とインデックス**をサポートします。

- **ベクトル型**：浮動小数点数の配列をネイティブに保存
- **類似度計算**：コサイン類似度、L2距離、内積などを効率的に計算
- **インデックス**：IVFFlat や HNSW インデックスで高速検索

### neighbor gem

Ruby ライブラリとして、pgvector とのインターフェースを提供：

```ruby
class Product < ApplicationRecord
  has_neighbors :embedding
end

# ベクトル検索の例
nearest = Product.nearest_neighbors(:embedding, to: vector, limit: 10)
```

## 開発時のコマンド

### コンテナの停止
```bash
docker-compose down
```

### ログの確認
```bash
docker-compose logs -f web    # Railsサーバーのログ
docker-compose logs -f db     # PostgreSQLのログ
```

### Rails コンソールでの確認
```bash
docker-compose exec web rails console
```

例えば、Product テーブルの内容確認：
```ruby
Product.all.map { |p| [p.name, p.embedding&.length] }
```

### 新しい商品を手動追加
```ruby
docker-compose exec web rails console

Product.create!(
  name: "新商品",
  description: "これは新しい商品の説明です",
  category: "カテゴリ",
  price: 10000,
  stock: 50
)
```

## トラブルシューティング

### Q: "type vector does not exist" というエラーが出る
**A:** pgvector 拡張が有効化されていません。以下でマイグレーション実行：
```bash
docker-compose exec web rails db:migrate
```

### Q: ベクトル検索で結果が返ってこない
**A:** 以下を確認してください：
1. 商品データが正しく投入されているか：`docker-compose exec web rails console` で `Product.count` を実行
2. 埋め込みベクトルが生成されているか：`Product.where.not(embedding: nil).count` を確認
3. OpenAI API キーが設定されているか：ダミー埋め込みでも動作のはずです

### Q: ローカルマシンから http://localhost:3000 にアクセスできない
**A:** Docker のポートマッピングを確認：
```bash
docker-compose ps
```
`PORTS` 列に `0.0.0.0:3000->3000/tcp` と表示されていれば OK です。

## 参考資料

- [pgvector GitHub](https://github.com/pgvector/pgvector)
- [neighbor gem](https://github.com/ankane/neighbor)
- [OpenAI API Documentation](https://platform.openai.com/docs)
- [PostgreSQL Documentation](https://www.postgresql.org/docs/)

---

**このプロジェクトは教育目的です。本番環境での使用は想定していません。**
