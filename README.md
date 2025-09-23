# 軟膏使用管理アプリ (Ointment Management App)

## 📱 プロジェクト概要

軟膏使用管理アプリは、美容目的または皮膚疾患患者の軟膏使用を効率的に管理し、医師との連携を促進するための統合医療システムです。IoTデバイスとモバイルアプリケーションを組み合わせ、リアルタイムでの使用量監視と医療データの分析を実現します。

### 🎯 主な機能

- **IoTデバイス連携**: Bluetooth LEを使用した軟膏使用量の自動記録
- **リアルタイム監視**: 使用パターンの可視化と異常検知
- **医師-患者連携**: 医療従事者向けダッシュボードと患者アプリ
- **データ分析**: 機械学習を活用した使用パターンの分析
- **通知システム**: 使用リマインダーと異常アラート
- **セキュリティ**: 医療データ用AES-256暗号化

## 🛠️ 技術スタック

### フロントエンド (モバイルアプリ)
- **React Native** + **Expo SDK 49**
- **TypeScript** - 型安全な開発
- **React Navigation 6** - ナビゲーション管理
- **Redux Toolkit** - 状態管理
- **React Hook Form** - フォーム管理
- **React Native Paper** - UIコンポーネント
- **React Native BLE Manager** - Bluetooth LE通信

### バックエンド
- **Node.js** + **Express.js** - RESTful API
- **TypeScript** - 型安全なサーバーサイド開発
- **Socket.io** - リアルタイム通信
- **JSON Web Token (JWT)** - 認証・認可
- **bcrypt** - パスワードハッシュ化
- **multer** - ファイルアップロード

### データベース
- **PostgreSQL 15** - メインデータベース
- **Redis** - セッション管理・キャッシュ
- **Prisma ORM** - データベースアクセス層

### インフラストラクチャ
- **Docker** + **Docker Compose** - コンテナ化
- **AWS S3** - ファイルストレージ
- **Firebase Cloud Messaging** - プッシュ通知
- **NGINX** - リバースプロキシ・ロードバランサー

### IoT・通信
- **Bluetooth Low Energy (BLE)** - デバイス通信
- **WebSocket** - リアルタイムデータ転送
- **HTTPS/TLS 1.3** - セキュア通信

## 🏗️ アーキテクチャ

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Mobile App    │    │   IoT Device    │    │  Medical Staff  │
│  (React Native) │    │    (BLE)        │    │   Dashboard     │
└─────────┬───────┘    └─────────┬───────┘    └─────────┬───────┘
          │                      │                      │
          └──────────────────────┼──────────────────────┘
                                 │
          ┌─────────────────────────────────────────────┐
          │              API Gateway                    │
          │            (Node.js/Express)               │
          └─────────────────┬───────────────────────────┘
                           │
    ┌──────────────────────┼──────────────────────┐
    │                      │                      │
┌───▼────┐        ┌────────▼────────┐     ┌──────▼──────┐
│PostgreSQL│        │      Redis      │     │   AWS S3    │
│Database │        │     Cache       │     │   Storage   │
└────────┘        └─────────────────┘     └─────────────┘
```

## 🚀 セットアップガイド

### 前提条件

- Node.js 18.17.0以上
- npm または yarn
- PostgreSQL 15以上
- Redis 7.0以上
- Docker & Docker Compose (推奨)

### 1. リポジトリのクローン

```bash
git clone https://github.com/your-username/ointment-management-app.git
cd ointment-management-app
```

### 2. 環境変数の設定

```bash
cp .env.example .env
# .envファイルを編集して必要な値を設定
```

### 3. Docker Composeでの起動 (推奨)

```bash
# 全サービスを一括で起動
docker-compose up -d

# データベースマイグレーション
docker-compose exec backend npm run migrate

# 初期データの投入
docker-compose exec backend npm run seed
```

### 4. ローカル開発環境

#### バックエンドAPI

```bash
cd backend
npm install
npm run migrate    # データベースマイグレーション
npm run seed       # 初期データ投入
npm run dev        # 開発サーバー起動 (http://localhost:3000)
```

#### モバイルアプリ

```bash
cd mobile
npm install
npm start          # Expo開発サーバー起動
```

### 5. データベースの初期化

```bash
# データベーススキーマの作成
psql -U postgres -d ointment_management < database/schema.sql

# マイグレーションファイルの実行
cd backend
npm run migrate:latest
```

## 📱 開発ワークフロー

### ブランチ戦略

- `main` - 本番環境用
- `develop` - 開発環境用
- `feature/*` - 機能開発用
- `hotfix/*` - 緊急修正用

### コードスタイル

```bash
# ESLint・Prettierによる自動フォーマット
npm run lint
npm run format

# 型チェック
npm run type-check

# テスト実行
npm test
```

### API開発

1. `/backend/src/routes/` にルートファイルを作成
2. `/backend/src/controllers/` にコントローラーロジックを実装
3. `/backend/src/models/` にデータモデルを定義
4. `/docs/design/api_specification.md` にAPI仕様を記載

### モバイルアプリ開発

1. `/mobile/src/screens/` に画面コンポーネントを作成
2. `/mobile/src/components/` に再利用可能なコンポーネントを実装
3. `/mobile/src/services/` にAPI通信ロジックを配置
4. `/mobile/src/store/` にRedux storeの設定

## 📊 データベース設計

システムには以下の主要テーブルがあります：

- `users` - ユーザー情報（患者・医療従事者）
- `iot_devices` - IoTデバイス管理
- `ointment_usages` - 軟膏使用記録
- `medical_records` - 医療記録
- `notifications` - 通知管理
- `user_sessions` - セッション管理
- `device_data_logs` - デバイスデータログ
- `analysis_results` - 分析結果
- `alert_rules` - アラートルール

詳細は `/database/schema.sql` を参照してください。

## 🔒 セキュリティ

- **データ暗号化**: AES-256による医療データの暗号化
- **認証**: JWT + OAuth 2.0による強固な認証システム
- **通信**: HTTPS/TLS 1.3による暗号化通信
- **データ保持**: GDPR準拠の7年間データ保持ポリシー
- **アクセス制御**: ロールベースのアクセス制御 (RBAC)

## 📈 監視・分析

### ログ管理
- 構造化ログによるアプリケーションログ
- データベースアクセスログ
- IoTデバイス通信ログ

### メトリクス
- 使用量トレンド分析
- ユーザーエンゲージメント指標
- システムパフォーマンス監視

## 🧪 テスト

```bash
# バックエンドテスト
cd backend
npm run test              # 単体テスト
npm run test:integration  # 統合テスト
npm run test:e2e         # E2Eテスト

# モバイルアプリテスト
cd mobile
npm run test             # Jestによる単体テスト
npm run test:detox       # Detoxによる統合テスト
```

## 📋 API仕様

RESTful APIの詳細仕様は以下を参照：
- [API仕様書](/docs/design/api_specification.md)
- [データベース設計](/docs/design/database_schema.md)
- [画面設計](/docs/design/screen_wireframes.md)

## 🚀 デプロイメント

### 本番環境

```bash
# Docker Composeによる本番デプロイ
docker-compose -f docker-compose.prod.yml up -d

# Kubernetesによるスケーラブルデプロイ
kubectl apply -f deployment/kubernetes/
```

### CI/CD パイプライン

GitHub Actionsによる自動デプロイが設定されています：
1. コードプッシュ
2. 自動テスト実行
3. Docker イメージビルド
4. 本番環境デプロイ

## 👥 貢献

1. このリポジトリをフォーク
2. フィーチャーブランチを作成 (`git checkout -b feature/amazing-feature`)
3. 変更をコミット (`git commit -m 'Add amazing feature'`)
4. ブランチにプッシュ (`git push origin feature/amazing-feature`)
5. プルリクエストを作成

## 📄 ライセンス

このプロジェクトは MIT ライセンスの下で公開されています。詳細は `LICENSE` ファイルを参照してください。

## 📞 サポート・お問い合わせ

- **開発チーム**: dev-team@ointment-app.com
- **技術サポート**: support@ointment-app.com
- **Issues**: GitHub Issues にて報告してください

## 📚 関連ドキュメント

- [システム設計書](/docs/design/software_design.md)
- [セットアップガイド](/docs/setup/)
- [開発者ガイド](/docs/development/)
- [API仕様書](/docs/design/api_specification.md)

---

**開発チーム**: Monitoring Concept Ltd.  
**最終更新**: 2024年9月
