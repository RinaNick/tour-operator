-- ============================================================
-- Тестовый набор данных для ИС «Туроператор» (TravelPro)
-- СУБД: PostgreSQL / MySQL-совместимый синтаксис
-- ============================================================

-- Очистка (если нужно пересоздать)
-- DROP TABLE IF EXISTS reviews, bookings, tours, users CASCADE;

-- ------------------------------------------------------------
-- Таблица пользователей
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS users (
    id              SERIAL PRIMARY KEY,
    login           VARCHAR(50)  NOT NULL UNIQUE,
    password_hash   VARCHAR(255) NOT NULL,          -- в реальном проекте bcrypt/argon2
    full_name       VARCHAR(150) NOT NULL,          -- ФИО (кириллица)
    phone           VARCHAR(20)  NOT NULL,          -- формат 8(XXX)XXX-XX-XX
    email           VARCHAR(100) NOT NULL UNIQUE,
    role            VARCHAR(20)  NOT NULL DEFAULT 'client'
                    CHECK (role IN ('client', 'manager', 'admin')),
    is_active       BOOLEAN      NOT NULL DEFAULT TRUE,
    created_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ------------------------------------------------------------
-- Таблица турпакетов
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS tours (
    id              SERIAL PRIMARY KEY,
    title           VARCHAR(200) NOT NULL,
    direction       VARCHAR(100) NOT NULL,          -- направление
    description     TEXT,
    route           TEXT,                            -- маршрут
    duration_days   INT          NOT NULL,
    price_from      DECIMAL(12,2) NOT NULL,
    available_from  DATE,
    available_to    DATE,
    is_active       BOOLEAN      NOT NULL DEFAULT TRUE,
    created_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP
);

-- ------------------------------------------------------------
-- Таблица заявок (бронирований)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS bookings (
    id              SERIAL PRIMARY KEY,
    booking_number  VARCHAR(20)  NOT NULL UNIQUE,   -- APP-XXXXXXXX
    user_id         INT          NOT NULL REFERENCES users(id),
    tour_id         INT          NOT NULL REFERENCES tours(id),
    participants    INT          NOT NULL DEFAULT 1 CHECK (participants > 0),
    departure_date  DATE         NOT NULL,
    accommodation   VARCHAR(50)  DEFAULT 'standard',
    payment_method  VARCHAR(30)  NOT NULL
                    CHECK (payment_method IN ('card', 'cash', 'transfer')),
    status          VARCHAR(20)  NOT NULL DEFAULT 'new'
                    CHECK (status IN ('new', 'confirmed', 'paid', 'cancelled')),
    comment         TEXT,
    manager_comment TEXT,
    created_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP
);

-- ------------------------------------------------------------
-- Таблица отзывов
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS reviews (
    id              SERIAL PRIMARY KEY,
    booking_id      INT          NOT NULL REFERENCES bookings(id),
    user_id         INT          NOT NULL REFERENCES users(id),
    rating          INT          NOT NULL CHECK (rating BETWEEN 1 AND 5),
    text            TEXT,
    created_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
-- ТЕСТОВЫЕ ДАННЫЕ
-- ============================================================

-- Пользователи (пароль для всех тестовых: password123)
-- Хеш — заглушка, в реальном проекте генерировать bcrypt
INSERT INTO users (login, password_hash, full_name, phone, email, role) VALUES
('admin',     '$2y$10$examplehashadmin',     'Администратор Системы',     '8(495)000-00-01', 'admin@travelpro.ru',     'admin'),
('manager1',  '$2y$10$examplehashmanager1',  'Смирнова Елена Викторовна', '8(495)000-00-02', 'manager1@travelpro.ru',  'manager'),
('manager2',  '$2y$10$examplehashmanager2',  'Кузнецов Алексей Петрович', '8(495)000-00-03', 'manager2@travelpro.ru',  'manager'),
('client01',  '$2y$10$examplehashclient01',  'Иванов Иван Иванович',      '8(916)123-45-67', 'ivanov@mail.ru',         'client'),
('client02',  '$2y$10$examplehashclient02',  'Петрова Анна Сергеевна',    '8(903)987-65-43', 'petrova@gmail.com',      'client'),
('client03',  '$2y$10$examplehashclient03',  'Сидоров Константин Владимирович', '8(926)555-11-22', 'sidorov@yandex.ru', 'client'),
('client04',  '$2y$10$examplehashclient04',  'Козлова Мария Александровна', '8(999)333-22-11', 'kozlova@mail.ru',     'client'),
('client05',  '$2y$10$examplehashclient05',  'Морозов Дмитрий Павлович',  '8(495)777-88-99', 'morozov@inbox.ru',       'client');

-- Турпакеты
INSERT INTO tours (title, direction, description, route, duration_days, price_from, available_from, available_to) VALUES
('Мальдивы — Райский отдых', 'Мальдивы',
 'Бунгало на воде, снорклинг, все включено. Идеально для медового месяца и спокойного отдыха.',
 'Мале → остров → экскурсии по лагунам', 10, 189000.00, '2026-11-01', '2027-04-30'),

('Алтай — Горный треккинг', 'Россия, Алтай',
 'Активный отдых: перевалы, озёра, ночёвки в кемпингах. Для любителей природы и походов.',
 'Барнаул → Чемал → Мультинские озёра → Каракольские озёра', 8, 45000.00, '2026-06-01', '2026-09-15'),

('Стамбул + Каппадокия', 'Турция',
 'История, бани, воздушные шары и вкуснейшая кухня. Групповой тур с русскоязычным гидом.',
 'Стамбул (3 дня) → Каппадокия (4 дня) → Стамбул', 9, 78000.00, '2026-03-01', '2026-11-30'),

('Рим — Вечный город', 'Италия, Рим',
 'Колизей, Ватикан, итальянская кухня. Экскурсии и свободное время для самостоятельных прогулок.',
 'Рим (исторический центр, Ватикан, Тиволи)', 7, 92000.00, '2026-03-15', '2026-10-31'),

('Хургада — All Inclusive', 'Египет, Хургада',
 'Пляж, дайвинг, развлечения. Отель 5★ с системой «всё включено».',
 'Хургада → экскурсии в Луксор (опционально)', 11, 65000.00, '2026-02-01', '2026-05-31'),

('Тбилиси и Казбеги', 'Грузия',
 'Горы, вино, гостеприимство. Гастрономический и культурный тур по Грузии.',
 'Тбилиси → Мцхета → Казбеги → Тбилиси', 6, 52000.00, '2026-04-01', '2026-10-15');

-- Заявки (бронирования)
INSERT INTO bookings (booking_number, user_id, tour_id, participants, departure_date, accommodation, payment_method, status, comment) VALUES
('APP-20261101', 4, 1, 2, '2026-12-05', 'villa',     'card',     'new',       'Хотим бунгало с видом на океан'),
('APP-20261028', 5, 2, 4, '2026-07-20', 'standard',  'transfer', 'confirmed', 'Есть дети 8 и 12 лет'),
('APP-20261025', 6, 3, 2, '2026-05-25', 'comfort',   'card',     'paid',      NULL),
('APP-20261022', 7, 4, 3, '2026-04-15', 'standard',  'cash',     'new',       'Нужен трансфер из аэропорта'),
('APP-20261018', 8, 5, 2, '2026-03-10', 'suite',     'card',     'cancelled', 'Отмена по семейным обстоятельствам'),
('APP-20261015', 5, 6, 5, '2026-06-12', 'any',       'transfer', 'confirmed', 'Группа друзей'),
('APP-20261010', 4, 1, 2, '2026-12-20', 'villa',     'card',     'paid',      NULL),
('APP-20261005', 6, 2, 2, '2026-08-01', 'standard',  'cash',     'new',       NULL);

-- Отзывы (только для завершённых/оплаченных)
INSERT INTO reviews (booking_id, user_id, rating, text) VALUES
(3, 6, 5, 'Отличный тур! Организация на высшем уровне, гид очень интересный. Рекомендую!'),
(7, 4, 5, 'Мальдивы превзошли все ожидания. Бунгало шикарное, еда отличная. Обязательно вернёмся.');

-- ============================================================
-- Полезные запросы для проверки
-- ============================================================

-- SELECT * FROM users;
-- SELECT * FROM tours WHERE is_active = TRUE;
-- SELECT b.booking_number, u.full_name, t.title, b.status, b.departure_date
-- FROM bookings b
-- JOIN users u ON b.user_id = u.id
-- JOIN tours t ON b.tour_id = t.id
-- ORDER BY b.created_at DESC;
