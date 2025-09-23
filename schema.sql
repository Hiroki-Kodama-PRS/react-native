-- 軟膏使用管理アプリ データベーススキーマ
-- PostgreSQL 15.0+ 対応
-- 作成日: 2024年9月23日
-- 開発者: Monitoring Concept Ltd.

-- ===================================
-- 1. 拡張機能の有効化
-- ===================================
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ===================================
-- 2. 基本テーブル
-- ===================================

-- ユーザーテーブル（患者・医療従事者）
CREATE TABLE users (
    user_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE,
    password_hash TEXT NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    user_type VARCHAR(20) NOT NULL CHECK (user_type IN ('patient', 'doctor', 'nurse', 'admin')),
    phone_number VARCHAR(20),
    date_of_birth DATE,
    gender VARCHAR(10) CHECK (gender IN ('male', 'female', 'other')),
    medical_id VARCHAR(50) UNIQUE, -- 患者番号または医療従事者ID
    profile_image_url TEXT,
    emergency_contact_name VARCHAR(100),
    emergency_contact_phone VARCHAR(20),
    language_preference VARCHAR(10) DEFAULT 'ja',
    timezone VARCHAR(50) DEFAULT 'Asia/Tokyo',
    is_active BOOLEAN DEFAULT true,
    email_verified BOOLEAN DEFAULT false,
    phone_verified BOOLEAN DEFAULT false,
    terms_accepted_at TIMESTAMP WITH TIME ZONE,
    privacy_accepted_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- IoTデバイステーブル
CREATE TABLE iot_devices (
    device_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    device_name VARCHAR(100) NOT NULL,
    device_type VARCHAR(50) NOT NULL DEFAULT 'ointment_dispenser',
    mac_address VARCHAR(17) NOT NULL UNIQUE, -- Bluetooth MACアドレス
    serial_number VARCHAR(50) NOT NULL UNIQUE,
    firmware_version VARCHAR(20),
    hardware_version VARCHAR(20),
    manufacturer VARCHAR(50) DEFAULT 'Monitoring Concept',
    model_number VARCHAR(50),
    battery_level INTEGER CHECK (battery_level >= 0 AND battery_level <= 100),
    signal_strength INTEGER, -- RSSI値 (dBm)
    calibration_factor DECIMAL(10,6) DEFAULT 1.000000, -- 重量補正係数
    last_sync_at TIMESTAMP WITH TIME ZONE,
    last_seen_at TIMESTAMP WITH TIME ZONE,
    device_status VARCHAR(20) DEFAULT 'active' CHECK (device_status IN ('active', 'inactive', 'maintenance', 'error')),
    location_description TEXT,
    installation_date DATE,
    warranty_expiry_date DATE,
    maintenance_schedule VARCHAR(50), -- 例: 'monthly', 'quarterly'
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- ユーザー-デバイス関連付けテーブル
CREATE TABLE user_devices (
    user_device_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    device_id UUID NOT NULL REFERENCES iot_devices(device_id) ON DELETE CASCADE,
    assigned_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    assigned_by UUID REFERENCES users(user_id),
    is_primary BOOLEAN DEFAULT false,
    nickname VARCHAR(100), -- デバイスのニックネーム
    notes TEXT,
    UNIQUE(user_id, device_id)
);

-- 軟膏使用記録テーブル
CREATE TABLE ointment_usages (
    usage_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    device_id UUID NOT NULL REFERENCES iot_devices(device_id) ON DELETE CASCADE,
    usage_timestamp TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    amount_used DECIMAL(8,3) NOT NULL CHECK (amount_used > 0), -- グラム単位
    ointment_type VARCHAR(100), -- 軟膏の種類
    body_part VARCHAR(50), -- 塗布部位
    symptoms_before TEXT, -- 使用前の症状
    symptoms_after TEXT, -- 使用後の症状（後で更新される場合あり）
    pain_level_before INTEGER CHECK (pain_level_before >= 1 AND pain_level_before <= 10),
    pain_level_after INTEGER CHECK (pain_level_after >= 1 AND pain_level_after <= 10),
    itching_level_before INTEGER CHECK (itching_level_before >= 1 AND itching_level_before <= 10),
    itching_level_after INTEGER CHECK (itching_level_after >= 1 AND itching_level_after <= 10),
    weather_condition VARCHAR(50),
    temperature DECIMAL(4,1),
    humidity INTEGER CHECK (humidity >= 0 AND humidity <= 100),
    stress_level INTEGER CHECK (stress_level >= 1 AND stress_level <= 10),
    sleep_quality INTEGER CHECK (sleep_quality >= 1 AND sleep_quality <= 10),
    usage_notes TEXT,
    auto_recorded BOOLEAN DEFAULT true, -- IoTデバイスによる自動記録かどうか
    verified_by_user BOOLEAN DEFAULT false, -- ユーザーによる確認済みかどうか
    data_source VARCHAR(20) DEFAULT 'iot_device' CHECK (data_source IN ('iot_device', 'manual_entry', 'import')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 医療記録テーブル
CREATE TABLE medical_records (
    record_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    patient_id UUID NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    doctor_id UUID REFERENCES users(user_id) ON DELETE SET NULL,
    record_date TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    record_type VARCHAR(50) NOT NULL CHECK (record_type IN ('consultation', 'prescription', 'diagnosis', 'lab_result', 'medication_change')),
    diagnosis TEXT,
    symptoms TEXT,
    prescribed_ointment VARCHAR(200),
    dosage_instructions TEXT,
    frequency_per_day INTEGER,
    treatment_duration_days INTEGER,
    severity_score INTEGER CHECK (severity_score >= 1 AND severity_score <= 10),
    improvement_notes TEXT,
    doctor_notes TEXT,
    patient_feedback TEXT,
    follow_up_date DATE,
    follow_up_required BOOLEAN DEFAULT false,
    medical_images JSONB, -- 医療画像のURL配列
    lab_results JSONB, -- 検査結果のJSON
    prescription_valid_until DATE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,

    -- 患者は必ずpatient、医師は必ずdoctor/nurseであることを保証
    CONSTRAINT check_patient_type CHECK (
        (SELECT user_type FROM users WHERE user_id = patient_id) = 'patient'
    ),
    CONSTRAINT check_doctor_type CHECK (
        doctor_id IS NULL OR 
        (SELECT user_type FROM users WHERE user_id = doctor_id) IN ('doctor', 'nurse')
    )
);

-- 通知テーブル
CREATE TABLE notifications (
    notification_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    notification_type VARCHAR(50) NOT NULL CHECK (notification_type IN ('usage_reminder', 'doctor_message', 'system_alert', 'appointment_reminder', 'medication_refill', 'device_low_battery')),
    title VARCHAR(200) NOT NULL,
    message TEXT NOT NULL,
    priority_level VARCHAR(20) DEFAULT 'medium' CHECK (priority_level IN ('low', 'medium', 'high', 'urgent')),
    delivery_method VARCHAR(30) DEFAULT 'push' CHECK (delivery_method IN ('push', 'email', 'sms', 'in_app')),
    scheduled_for TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    delivered_at TIMESTAMP WITH TIME ZONE,
    read_at TIMESTAMP WITH TIME ZONE,
    action_taken BOOLEAN DEFAULT false,
    action_taken_at TIMESTAMP WITH TIME ZONE,
    related_usage_id UUID REFERENCES ointment_usages(usage_id) ON DELETE SET NULL,
    related_record_id UUID REFERENCES medical_records(record_id) ON DELETE SET NULL,
    related_device_id UUID REFERENCES iot_devices(device_id) ON DELETE SET NULL,
    metadata JSONB, -- 通知関連の追加データ
    expires_at TIMESTAMP WITH TIME ZONE,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- ユーザーセッションテーブル
CREATE TABLE user_sessions (
    session_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    device_info JSONB, -- デバイス情報（OS, ブラウザ等）
    ip_address INET,
    user_agent TEXT,
    login_time TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    last_activity TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    logout_time TIMESTAMP WITH TIME ZONE,
    session_token_hash TEXT NOT NULL,
    refresh_token_hash TEXT,
    is_active BOOLEAN DEFAULT true,
    expires_at TIMESTAMP WITH TIME ZONE NOT NULL,
    location_country VARCHAR(50),
    location_city VARCHAR(100),
    login_method VARCHAR(20) DEFAULT 'password' CHECK (login_method IN ('password', 'oauth', 'biometric', '2fa'))
);

-- デバイスデータログテーブル（IoTデバイスからの生データ）
CREATE TABLE device_data_logs (
    log_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    device_id UUID NOT NULL REFERENCES iot_devices(device_id) ON DELETE CASCADE,
    user_id UUID REFERENCES users(user_id) ON DELETE SET NULL,
    log_timestamp TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    data_type VARCHAR(50) NOT NULL CHECK (data_type IN ('weight_measurement', 'usage_detection', 'battery_status', 'temperature', 'connectivity', 'error')),
    raw_data JSONB NOT NULL, -- センサーからの生データ
    processed_data JSONB, -- 処理後のデータ
    weight_before DECIMAL(8,3), -- 使用前重量
    weight_after DECIMAL(8,3), -- 使用後重量
    calculated_usage DECIMAL(8,3), -- 計算された使用量
    confidence_score DECIMAL(3,2) CHECK (confidence_score >= 0 AND confidence_score <= 1), -- データの信頼度
    processing_status VARCHAR(20) DEFAULT 'pending' CHECK (processing_status IN ('pending', 'processed', 'error', 'ignored')),
    error_message TEXT,
    related_usage_id UUID REFERENCES ointment_usages(usage_id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 分析結果テーブル
CREATE TABLE analysis_results (
    analysis_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    analysis_type VARCHAR(50) NOT NULL CHECK (analysis_type IN ('usage_trend', 'symptom_correlation', 'effectiveness_analysis', 'adherence_report', 'prediction')),
    analysis_period_start DATE NOT NULL,
    analysis_period_end DATE NOT NULL,
    total_usage_count INTEGER,
    average_daily_usage DECIMAL(8,3),
    usage_trend VARCHAR(20) CHECK (usage_trend IN ('increasing', 'decreasing', 'stable', 'irregular')),
    adherence_rate DECIMAL(5,2) CHECK (adherence_rate >= 0 AND adherence_rate <= 100), -- 遵守率（%）
    symptom_improvement_rate DECIMAL(5,2),
    key_insights JSONB, -- 主要な洞察データ
    recommendations JSONB, -- 推奨事項
    charts_data JSONB, -- グラフ用データ
    confidence_interval DECIMAL(5,2),
    statistical_significance BOOLEAN,
    analyzed_by VARCHAR(50) DEFAULT 'system', -- 分析実行者（system, doctor, etc）
    analysis_method VARCHAR(100), -- 使用したアルゴリズム・手法
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    valid_until TIMESTAMP WITH TIME ZONE
);

-- ===================================
-- 3. インデックス作成
-- ===================================

-- ユーザーテーブル
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_username ON users(username);
CREATE INDEX idx_users_user_type ON users(user_type);
CREATE INDEX idx_users_medical_id ON users(medical_id);
CREATE INDEX idx_users_active ON users(is_active);

-- IoTデバイステーブル
CREATE INDEX idx_iot_devices_mac_address ON iot_devices(mac_address);
CREATE INDEX idx_iot_devices_serial_number ON iot_devices(serial_number);
CREATE INDEX idx_iot_devices_status ON iot_devices(device_status);
CREATE INDEX idx_iot_devices_last_seen ON iot_devices(last_seen_at);

-- ユーザー-デバイス関連付け
CREATE INDEX idx_user_devices_user_id ON user_devices(user_id);
CREATE INDEX idx_user_devices_device_id ON user_devices(device_id);
CREATE INDEX idx_user_devices_primary ON user_devices(user_id, is_primary);

-- 軟膏使用記録
CREATE INDEX idx_ointment_usages_user_id ON ointment_usages(user_id);
CREATE INDEX idx_ointment_usages_device_id ON ointment_usages(device_id);
CREATE INDEX idx_ointment_usages_timestamp ON ointment_usages(usage_timestamp);
CREATE INDEX idx_ointment_usages_user_timestamp ON ointment_usages(user_id, usage_timestamp);
CREATE INDEX idx_ointment_usages_date ON ointment_usages(DATE(usage_timestamp));

-- 医療記録
CREATE INDEX idx_medical_records_patient_id ON medical_records(patient_id);
CREATE INDEX idx_medical_records_doctor_id ON medical_records(doctor_id);
CREATE INDEX idx_medical_records_date ON medical_records(record_date);
CREATE INDEX idx_medical_records_type ON medical_records(record_type);
CREATE INDEX idx_medical_records_follow_up ON medical_records(follow_up_required, follow_up_date);

-- 通知
CREATE INDEX idx_notifications_user_id ON notifications(user_id);
CREATE INDEX idx_notifications_type ON notifications(notification_type);
CREATE INDEX idx_notifications_scheduled ON notifications(scheduled_for);
CREATE INDEX idx_notifications_unread ON notifications(user_id, read_at) WHERE read_at IS NULL;
CREATE INDEX idx_notifications_active ON notifications(is_active, expires_at);

-- セッション
CREATE INDEX idx_user_sessions_user_id ON user_sessions(user_id);
CREATE INDEX idx_user_sessions_token ON user_sessions(session_token_hash);
CREATE INDEX idx_user_sessions_active ON user_sessions(is_active, expires_at);
CREATE INDEX idx_user_sessions_activity ON user_sessions(last_activity);

-- デバイスログ
CREATE INDEX idx_device_data_logs_device_id ON device_data_logs(device_id);
CREATE INDEX idx_device_data_logs_timestamp ON device_data_logs(log_timestamp);
CREATE INDEX idx_device_data_logs_user_device_time ON device_data_logs(user_id, device_id, log_timestamp);
CREATE INDEX idx_device_data_logs_status ON device_data_logs(processing_status);

-- 分析結果
CREATE INDEX idx_analysis_results_user_id ON analysis_results(user_id);
CREATE INDEX idx_analysis_results_type ON analysis_results(analysis_type);
CREATE INDEX idx_analysis_results_period ON analysis_results(analysis_period_start, analysis_period_end);

-- ===================================
-- 4. トリガー関数
-- ===================================

-- updated_atを自動更新する関数
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- 各テーブルにupdated_atトリガーを設定
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_iot_devices_updated_at BEFORE UPDATE ON iot_devices
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_ointment_usages_updated_at BEFORE UPDATE ON ointment_usages
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_medical_records_updated_at BEFORE UPDATE ON medical_records
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ===================================
-- 5. サンプルデータ（開発用）
-- ===================================

-- 管理者ユーザー
INSERT INTO users (username, email, password_hash, full_name, user_type, medical_id, is_active, email_verified)
VALUES 
('admin', 'admin@monitoring-concept.com', crypt('admin123', gen_salt('bf')), '管理者', 'admin', 'ADM001', true, true);

-- サンプル医師
INSERT INTO users (username, email, password_hash, full_name, user_type, phone_number, medical_id, is_active, email_verified)
VALUES 
('dr_tanaka', 'tanaka@hospital.com', crypt('doctor123', gen_salt('bf')), '田中 太郎', 'doctor', '03-1234-5678', 'DOC001', true, true),
('nurse_sato', 'sato@hospital.com', crypt('nurse123', gen_salt('bf')), '佐藤 花子', 'nurse', '03-1234-5679', 'NUR001', true, true);

-- サンプル患者
INSERT INTO users (username, email, password_hash, full_name, user_type, date_of_birth, gender, phone_number, medical_id, is_active, email_verified)
VALUES 
('patient_yamada', 'yamada@example.com', crypt('patient123', gen_salt('bf')), '山田 次郎', 'patient', '1990-05-15', 'male', '090-1234-5678', 'PAT001', true, true),
('patient_suzuki', 'suzuki@example.com', crypt('patient456', gen_salt('bf')), '鈴木 美咲', 'patient', '1985-12-20', 'female', '090-8765-4321', 'PAT002', true, true);

-- サンプルIoTデバイス
INSERT INTO iot_devices (device_name, mac_address, serial_number, firmware_version, battery_level, device_status)
VALUES 
('軟膏ディスペンサー #1', '00:11:22:33:44:55', 'OD-2024-001', 'v1.2.3', 85, 'active'),
('軟膏ディスペンサー #2', '00:11:22:33:44:56', 'OD-2024-002', 'v1.2.3', 92, 'active');

-- ユーザーとデバイスの関連付け
INSERT INTO user_devices (user_id, device_id, is_primary, nickname)
SELECT 
    (SELECT user_id FROM users WHERE username = 'patient_yamada'),
    (SELECT device_id FROM iot_devices WHERE serial_number = 'OD-2024-001'),
    true,
    '寝室用ディスペンサー';

INSERT INTO user_devices (user_id, device_id, is_primary, nickname)
SELECT 
    (SELECT user_id FROM users WHERE username = 'patient_suzuki'),
    (SELECT device_id FROM iot_devices WHERE serial_number = 'OD-2024-002'),
    true,
    'リビング用ディスペンサー';

-- ===================================
-- 6. ビュー作成
-- ===================================

-- ユーザーの最新使用データビュー
CREATE VIEW latest_usage_by_user AS
SELECT DISTINCT ON (u.user_id)
    u.user_id,
    u.full_name,
    u.user_type,
    ou.usage_id,
    ou.usage_timestamp,
    ou.amount_used,
    ou.ointment_type,
    ou.body_part,
    d.device_name
FROM users u
LEFT JOIN ointment_usages ou ON u.user_id = ou.user_id
LEFT JOIN iot_devices d ON ou.device_id = d.device_id
WHERE u.user_type = 'patient'
ORDER BY u.user_id, ou.usage_timestamp DESC;

-- デバイス別使用統計ビュー
CREATE VIEW device_usage_stats AS
SELECT 
    d.device_id,
    d.device_name,
    d.serial_number,
    COUNT(ou.usage_id) as total_usages,
    SUM(ou.amount_used) as total_amount_used,
    AVG(ou.amount_used) as avg_amount_per_usage,
    MAX(ou.usage_timestamp) as last_usage_time,
    d.battery_level,
    d.device_status
FROM iot_devices d
LEFT JOIN ointment_usages ou ON d.device_id = ou.device_id
GROUP BY d.device_id, d.device_name, d.serial_number, d.battery_level, d.device_status;

-- ===================================
-- 7. パフォーマンス最適化設定
-- ===================================

-- パーティション用の関数（大量データ対応）
-- 月単位でパーティション分割する例（ointment_usagesテーブル用）
/*
CREATE TABLE ointment_usages_template (
    LIKE ointment_usages INCLUDING ALL
) PARTITION BY RANGE (usage_timestamp);

-- 例: 2024年10月用パーティション
CREATE TABLE ointment_usages_2024_10 PARTITION OF ointment_usages_template
FOR VALUES FROM ('2024-10-01') TO ('2024-11-01');
*/

-- VACUUM とANALYZE の自動実行設定
-- これは通常はpostgresql.confで設定しますが、参考として記載
/*
ALTER TABLE ointment_usages SET (autovacuum_vacuum_scale_factor = 0.1);
ALTER TABLE device_data_logs SET (autovacuum_vacuum_scale_factor = 0.05);
*/

COMMENT ON DATABASE ointment_management IS '軟膏使用管理システム - IoT連携医療データベース';
