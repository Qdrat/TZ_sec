-- Инициализация базы данных для сервиса ремонта

-- Создание расширений
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Создание индексов для оптимизации
CREATE INDEX IF NOT EXISTS idx_users_phone ON users(phone_number);
CREATE INDEX IF NOT EXISTS idx_orders_status ON orders(status);
CREATE INDEX IF NOT EXISTS idx_orders_client ON orders(client_id);
CREATE INDEX IF NOT EXISTS idx_orders_service ON orders(service_id);
CREATE INDEX IF NOT EXISTS idx_orders_pvz ON orders(receive_pvz_id, delivery_pvz_id);

-- Создание функции для генерации короткого ID заказа
CREATE OR REPLACE FUNCTION generate_short_id() RETURNS TEXT AS $$
DECLARE
    chars TEXT := 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    result TEXT := '';
    i INTEGER;
BEGIN
    FOR i IN 1..3 LOOP
        result := result || substr(chars, floor(random() * length(chars) + 1)::integer, 1);
    END LOOP;
    RETURN result;
END;
$$ LANGUAGE plpgsql;

-- Создание триггера для автоматической генерации короткого ID
CREATE OR REPLACE FUNCTION set_short_id() RETURNS TRIGGER AS $$
BEGIN
    IF NEW.short_id IS NULL THEN
        NEW.short_id := generate_short_id();
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Создание триггера для обновления рейтинга сервиса
CREATE OR REPLACE FUNCTION update_service_rating() RETURNS TRIGGER AS $$
BEGIN
    -- Обновляем средний рейтинг и количество отзывов
    UPDATE services 
    SET 
        average_rating = (
            SELECT COALESCE(AVG(rating), 0) 
            FROM reviews 
            WHERE service_id = NEW.service_id 
            AND is_deleted = false
        ),
        total_reviews = (
            SELECT COUNT(*) 
            FROM reviews 
            WHERE service_id = NEW.service_id 
            AND is_deleted = false
        )
    WHERE id = NEW.service_id;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Создание триггера для обновления времени изменения заказа
CREATE OR REPLACE FUNCTION update_order_updated_at() RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Применение триггеров
DROP TRIGGER IF EXISTS trigger_set_short_id ON orders;
CREATE TRIGGER trigger_set_short_id
    BEFORE INSERT ON orders
    FOR EACH ROW
    EXECUTE FUNCTION set_short_id();

DROP TRIGGER IF EXISTS trigger_update_service_rating ON reviews;
CREATE TRIGGER trigger_update_service_rating
    AFTER INSERT OR UPDATE OR DELETE ON reviews
    FOR EACH ROW
    EXECUTE FUNCTION update_service_rating();

DROP TRIGGER IF EXISTS trigger_update_order_updated_at ON orders;
CREATE TRIGGER trigger_update_order_updated_at
    BEFORE UPDATE ON orders
    FOR EACH ROW
    EXECUTE FUNCTION update_order_updated_at();

-- Вставка тестовых данных
INSERT INTO users (phone_number, name, role, is_active) VALUES 
('+7 900 123-45-67', 'Тестовый клиент', 'client', true),
('+7 900 234-56-78', 'Тестовый сервис', 'service', true),
('+7 900 345-67-89', 'Тестовый ПВЗ', 'pvz', true)
ON CONFLICT (phone_number) DO NOTHING;

-- Создание тестового ПВЗ
INSERT INTO pvz (user_id, name, address, latitude, longitude, working_hours, accepts_tech, accepts_clothes, accepts_shoes, is_active)
SELECT u.id, 'ПВЗ Тестовый', 'г. Москва, ул. Тестовая, д. 1', 55.7558, 37.6176, '9:00-21:00', true, true, true, true
FROM users u WHERE u.phone_number = '+7 900 345-67-89'
ON CONFLICT DO NOTHING;

-- Создание тестового сервиса
INSERT INTO services (user_id, company_name, inn, activity_type, description, phone, email, verification_status, average_rating, total_reviews)
SELECT u.id, 'Тестовый сервис ремонта', '1234567890', 'ремонт', 'Ремонтируем телефоны и технику', '+7 900 234-56-78', 'test@service.com', 'verified', 0.0, 0
FROM users u WHERE u.phone_number = '+7 900 234-56-78'
ON CONFLICT DO NOTHING;
