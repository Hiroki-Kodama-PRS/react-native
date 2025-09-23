# API仕様書

## 軟膏使用管理システム REST API

### 基本情報

- **ベースURL**: `https://api.ointment-management.com/v1`
- **認証方式**: Bearer Token (JWT)
- **レスポンス形式**: JSON
- **日時形式**: ISO 8601 (UTC)
- **文字エンコード**: UTF-8

### 共通ヘッダー

```http
Content-Type: application/json
Authorization: Bearer {jwt_token}
Accept: application/json
X-API-Version: 1.0
```

### レスポンス構造

#### 成功レスポンス
```json
{
  "success": true,
  "data": {
    // リクエストに応じたデータ
  },
  "message": "成功メッセージ",
  "timestamp": "2024-09-23T08:52:30.123Z"
}
```

#### エラーレスポンス
```json
{
  "success": false,
  "error": {
    "code": "ERROR_CODE",
    "message": "エラーメッセージ",
    "details": "詳細なエラー情報"
  },
  "timestamp": "2024-09-23T08:52:30.123Z"
}
```

### HTTPステータスコード

- `200 OK` - 成功
- `201 Created` - リソースの作成成功
- `400 Bad Request` - リクエストエラー
- `401 Unauthorized` - 認証エラー
- `403 Forbidden` - 権限エラー
- `404 Not Found` - リソースが見つからない
- `422 Unprocessable Entity` - バリデーションエラー
- `500 Internal Server Error` - サーバーエラー

---

## 認証・認可

### 1. ユーザー登録

**POST** `/auth/register`

```json
{
  "username": "patient_yamada",
  "email": "yamada@example.com",
  "password": "SecurePassword123!",
  "full_name": "山田 次郎",
  "user_type": "patient",
  "phone_number": "090-1234-5678",
  "date_of_birth": "1990-05-15",
  "gender": "male"
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "user_id": "uuid-string",
    "username": "patient_yamada",
    "email": "yamada@example.com",
    "full_name": "山田 次郎",
    "user_type": "patient",
    "created_at": "2024-09-23T08:52:30.123Z"
  }
}
```

### 2. ログイン

**POST** `/auth/login`

```json
{
  "email": "yamada@example.com",
  "password": "SecurePassword123!"
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "access_token": "jwt-access-token",
    "refresh_token": "jwt-refresh-token",
    "expires_in": 3600,
    "user": {
      "user_id": "uuid-string",
      "username": "patient_yamada",
      "email": "yamada@example.com",
      "full_name": "山田 次郎",
      "user_type": "patient"
    }
  }
}
```

### 3. トークン更新

**POST** `/auth/refresh`

```json
{
  "refresh_token": "jwt-refresh-token"
}
```

### 4. ログアウト

**POST** `/auth/logout`

```json
{
  "refresh_token": "jwt-refresh-token"
}
```

---

## ユーザー管理

### 1. プロフィール取得

**GET** `/users/profile`

**Response:**
```json
{
  "success": true,
  "data": {
    "user_id": "uuid-string",
    "username": "patient_yamada",
    "email": "yamada@example.com",
    "full_name": "山田 次郎",
    "user_type": "patient",
    "phone_number": "090-1234-5678",
    "date_of_birth": "1990-05-15",
    "gender": "male",
    "medical_id": "PAT001",
    "profile_image_url": "https://cdn.example.com/profile.jpg",
    "language_preference": "ja",
    "timezone": "Asia/Tokyo",
    "created_at": "2024-09-23T08:52:30.123Z",
    "updated_at": "2024-09-23T08:52:30.123Z"
  }
}
```

### 2. プロフィール更新

**PUT** `/users/profile`

```json
{
  "full_name": "山田 次郎",
  "phone_number": "090-1234-5678",
  "language_preference": "ja",
  "timezone": "Asia/Tokyo"
}
```

### 3. パスワード変更

**PUT** `/users/change-password`

```json
{
  "current_password": "CurrentPassword123!",
  "new_password": "NewPassword123!"
}
```

---

## IoTデバイス管理

### 1. デバイス一覧取得

**GET** `/devices`

**Query Parameters:**
- `status`: デバイス状態でフィルタ (`active`, `inactive`, `maintenance`, `error`)
- `page`: ページ番号 (デフォルト: 1)
- `limit`: 1ページあたりの件数 (デフォルト: 20)

**Response:**
```json
{
  "success": true,
  "data": {
    "devices": [
      {
        "device_id": "uuid-string",
        "device_name": "軟膏ディスペンサー #1",
        "device_type": "ointment_dispenser",
        "mac_address": "00:11:22:33:44:55",
        "serial_number": "OD-2024-001",
        "firmware_version": "v1.2.3",
        "battery_level": 85,
        "device_status": "active",
        "last_seen_at": "2024-09-23T08:52:30.123Z",
        "nickname": "寝室用ディスペンサー"
      }
    ],
    "pagination": {
      "current_page": 1,
      "total_pages": 1,
      "total_count": 1,
      "per_page": 20
    }
  }
}
```

### 2. デバイス登録

**POST** `/devices`

```json
{
  "device_name": "軟膏ディスペンサー #3",
  "mac_address": "00:11:22:33:44:57",
  "serial_number": "OD-2024-003",
  "nickname": "洗面所用ディスペンサー"
}
```

### 3. デバイス詳細取得

**GET** `/devices/{device_id}`

### 4. デバイス更新

**PUT** `/devices/{device_id}`

```json
{
  "device_name": "軟膏ディスペンサー #1 (更新済)",
  "nickname": "寝室用ディスペンサー",
  "location_description": "寝室のベッドサイドテーブル"
}
```

### 5. デバイス削除

**DELETE** `/devices/{device_id}`

---

## 軟膏使用記録

### 1. 使用記録一覧取得

**GET** `/usage-records`

**Query Parameters:**
- `start_date`: 開始日 (YYYY-MM-DD)
- `end_date`: 終了日 (YYYY-MM-DD)
- `device_id`: デバイスIDでフィルタ
- `ointment_type`: 軟膏タイプでフィルタ
- `page`: ページ番号
- `limit`: 1ページあたりの件数

**Response:**
```json
{
  "success": true,
  "data": {
    "usage_records": [
      {
        "usage_id": "uuid-string",
        "user_id": "uuid-string",
        "device_id": "uuid-string",
        "usage_timestamp": "2024-09-23T08:52:30.123Z",
        "amount_used": 2.5,
        "ointment_type": "ステロイド軟膏",
        "body_part": "右肘",
        "pain_level_before": 7,
        "pain_level_after": 3,
        "itching_level_before": 8,
        "itching_level_after": 2,
        "auto_recorded": true,
        "verified_by_user": true,
        "device_name": "軟膏ディスペンサー #1"
      }
    ],
    "summary": {
      "total_amount": 15.2,
      "usage_count": 8,
      "average_amount": 1.9
    },
    "pagination": {
      "current_page": 1,
      "total_pages": 1,
      "total_count": 8,
      "per_page": 20
    }
  }
}
```

### 2. 使用記録作成（手動入力）

**POST** `/usage-records`

```json
{
  "device_id": "uuid-string",
  "amount_used": 2.5,
  "ointment_type": "ステロイド軟膏",
  "body_part": "右肘",
  "pain_level_before": 7,
  "itching_level_before": 8,
  "usage_notes": "就寝前の使用",
  "auto_recorded": false,
  "data_source": "manual_entry"
}
```

### 3. 使用記録詳細取得

**GET** `/usage-records/{usage_id}`

### 4. 使用記録更新

**PUT** `/usage-records/{usage_id}`

```json
{
  "pain_level_after": 3,
  "itching_level_after": 2,
  "symptoms_after": "かゆみが軽減された",
  "verified_by_user": true
}
```

### 5. 使用記録削除

**DELETE** `/usage-records/{usage_id}`

---

## 医療記録

### 1. 医療記録一覧取得

**GET** `/medical-records`

**Query Parameters:**
- `patient_id`: 患者ID（医師用）
- `record_type`: 記録タイプでフィルタ
- `start_date`: 開始日
- `end_date`: 終了日

### 2. 医療記録作成

**POST** `/medical-records`

```json
{
  "patient_id": "uuid-string",
  "record_type": "consultation",
  "diagnosis": "アトピー性皮膚炎の症状改善",
  "symptoms": "右肘の炎症が軽減",
  "prescribed_ointment": "ステロイド軟膏 0.1%",
  "dosage_instructions": "1日2回、薄く塗布",
  "frequency_per_day": 2,
  "treatment_duration_days": 14,
  "severity_score": 4,
  "doctor_notes": "継続的な観察が必要",
  "follow_up_required": true,
  "follow_up_date": "2024-10-07"
}
```

### 3. 医療記録詳細取得

**GET** `/medical-records/{record_id}`

### 4. 医療記録更新

**PUT** `/medical-records/{record_id}`

---

## 通知管理

### 1. 通知一覧取得

**GET** `/notifications`

**Query Parameters:**
- `unread_only`: 未読のみ (true/false)
- `notification_type`: 通知タイプでフィルタ
- `page`: ページ番号
- `limit`: 1ページあたりの件数

### 2. 通知作成

**POST** `/notifications`

```json
{
  "notification_type": "usage_reminder",
  "title": "軟膏使用のリマインダー",
  "message": "朝の軟膏使用時間です",
  "priority_level": "medium",
  "delivery_method": "push",
  "scheduled_for": "2024-09-23T09:00:00.000Z"
}
```

### 3. 通知既読化

**PUT** `/notifications/{notification_id}/read`

### 4. 通知一括既読化

**PUT** `/notifications/read-all`

---

## 分析・統計

### 1. 使用統計取得

**GET** `/analytics/usage-stats`

**Query Parameters:**
- `period`: 期間 (`week`, `month`, `quarter`, `year`)
- `start_date`: 開始日
- `end_date`: 終了日

**Response:**
```json
{
  "success": true,
  "data": {
    "summary": {
      "total_usage_count": 56,
      "total_amount_used": 112.5,
      "average_daily_usage": 1.8,
      "adherence_rate": 85.7
    },
    "daily_usage": [
      {
        "date": "2024-09-23",
        "usage_count": 3,
        "total_amount": 5.2,
        "average_amount": 1.73
      }
    ],
    "trends": {
      "usage_trend": "stable",
      "symptom_improvement": 75.5
    }
  }
}
```

### 2. 症状分析

**GET** `/analytics/symptom-analysis`

### 3. 効果測定

**GET** `/analytics/effectiveness`

---

## WebSocket API

### 接続エンドポイント

**WebSocket** `wss://api.ointment-management.com/ws`

### 認証

接続時にクエリパラメータでJWTトークンを送信：
```
wss://api.ointment-management.com/ws?token={jwt_token}
```

### メッセージフォーマット

#### リアルタイム使用データ受信

```json
{
  "type": "usage_data",
  "data": {
    "device_id": "uuid-string",
    "user_id": "uuid-string",
    "timestamp": "2024-09-23T08:52:30.123Z",
    "amount_used": 2.1,
    "confidence_score": 0.95,
    "battery_level": 83
  }
}
```

#### デバイス状態更新

```json
{
  "type": "device_status",
  "data": {
    "device_id": "uuid-string",
    "status": "active",
    "battery_level": 80,
    "signal_strength": -45,
    "last_seen_at": "2024-09-23T08:52:30.123Z"
  }
}
```

#### 通知プッシュ

```json
{
  "type": "notification",
  "data": {
    "notification_id": "uuid-string",
    "title": "軟膏使用のリマインダー",
    "message": "朝の軟膏使用時間です",
    "priority_level": "medium",
    "created_at": "2024-09-23T08:52:30.123Z"
  }
}
```

---

## エラーコード

| コード | 説明 |
|--------|------|
| `INVALID_REQUEST` | リクエスト形式が不正 |
| `AUTHENTICATION_FAILED` | 認証失敗 |
| `INSUFFICIENT_PERMISSIONS` | 権限不足 |
| `VALIDATION_ERROR` | バリデーションエラー |
| `RESOURCE_NOT_FOUND` | リソースが見つからない |
| `DEVICE_NOT_CONNECTED` | デバイスが接続されていない |
| `DEVICE_LOW_BATTERY` | デバイスのバッテリー残量不足 |
| `DATA_PROCESSING_ERROR` | データ処理エラー |
| `RATE_LIMIT_EXCEEDED` | レート制限超過 |
| `INTERNAL_SERVER_ERROR` | サーバー内部エラー |

---

## レート制限

- **認証エンドポイント**: 10回/分
- **一般API**: 100回/分
- **WebSocket**: 1000メッセージ/分

制限に達した場合、HTTP 429 Too Many Requestsが返されます。

---

## セキュリティ

### 医療データ暗号化

すべての医療データはAES-256で暗号化されて保存されます。

### CORS設定

```javascript
{
  "origin": [
    "https://app.ointment-management.com",
    "http://localhost:3000",
    "exp://localhost:19000"
  ],
  "methods": ["GET", "POST", "PUT", "DELETE"],
  "allowedHeaders": ["Content-Type", "Authorization", "X-API-Version"]
}
```

### API バージョニング

現在のAPIバージョン: `v1`

将来的な変更はヘッダーまたはURLパスでバージョン管理を行います：
- ヘッダー: `X-API-Version: 1.0`
- URL: `/v1/endpoint`

---

## SDK・クライアントライブラリ

- **JavaScript/TypeScript**: `@ointment-management/js-sdk`
- **React Native**: `@ointment-management/react-native-sdk`
- **Python**: `ointment-management-python`

### 使用例（React Native）

```typescript
import { OintmentAPI } from '@ointment-management/react-native-sdk';

const api = new OintmentAPI({
  baseURL: 'https://api.ointment-management.com/v1',
  token: 'your-jwt-token'
});

// 使用記録取得
const usageRecords = await api.usageRecords.list({
  start_date: '2024-09-01',
  end_date: '2024-09-30'
});

// WebSocket接続
api.connect();
api.on('usage_data', (data) => {
  console.log('新しい使用データ:', data);
});
```
