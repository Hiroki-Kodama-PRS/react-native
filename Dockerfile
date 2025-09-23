FROM node:18-alpine

# 作業ディレクトリ設定
WORKDIR /app

# パッケージファイルコピー
COPY package*.json ./

# 依存関係インストール
RUN npm ci --only=production

# アプリケーションファイルコピー
COPY . .

# ヘルスチェック
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD curl -f http://localhost:3000/health || exit 1

# 非rootユーザーで実行
USER node

# ポート公開
EXPOSE 3000

# アプリケーション開始
CMD ["npm", "start"]
