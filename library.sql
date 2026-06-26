-- ============================================================
-- БАЗА ДАННЫХ: library_db
-- ============================================================

-- Создаём базу данных (если не существует)
CREATE DATABASE IF NOT EXISTS library_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE library_db;

-- ============================================================
-- 1. ТАБЛИЦА: authors (авторы)
-- ============================================================
CREATE TABLE IF NOT EXISTS authors (
                                       author_id INT AUTO_INCREMENT PRIMARY KEY,
                                       first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    birth_year YEAR,
    country VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 2. ТАБЛИЦА: books (книги)
-- ============================================================
CREATE TABLE IF NOT EXISTS books (
                                     book_id INT AUTO_INCREMENT PRIMARY KEY,
                                     title VARCHAR(200) NOT NULL,
    author_id INT NOT NULL,
    genre VARCHAR(50),
    publication_year YEAR,
    isbn VARCHAR(20) UNIQUE,
    total_copies INT DEFAULT 1,
    available_copies INT DEFAULT 1,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (author_id) REFERENCES authors(author_id) ON DELETE CASCADE
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 3. ТАБЛИЦА: readers (читатели)
-- ============================================================
CREATE TABLE IF NOT EXISTS readers (
                                       reader_id INT AUTO_INCREMENT PRIMARY KEY,
                                       first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    middle_name VARCHAR(50),
    birth_date DATE,
    phone VARCHAR(20),
    email VARCHAR(100) UNIQUE,
    address VARCHAR(255),
    registration_date DATE DEFAULT (CURDATE()),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 4. ТАБЛИЦА: loans (выдача книг)
-- ============================================================
CREATE TABLE IF NOT EXISTS loans (
                                     loan_id INT AUTO_INCREMENT PRIMARY KEY,
                                     book_id INT NOT NULL,
                                     reader_id INT NOT NULL,
                                     loan_date DATE NOT NULL DEFAULT (CURDATE()),
    due_date DATE NOT NULL,
    return_date DATE,
    status ENUM('active', 'overdue', 'returned') DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (book_id) REFERENCES books(book_id) ON DELETE CASCADE,
    FOREIGN KEY (reader_id) REFERENCES readers(reader_id) ON DELETE CASCADE,
    CHECK (due_date >= loan_date)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 5. ТАБЛИЦА: reviews (отзывы)
-- ============================================================
CREATE TABLE IF NOT EXISTS reviews (
                                       review_id INT AUTO_INCREMENT PRIMARY KEY,
                                       book_id INT NOT NULL,
                                       reader_id INT NOT NULL,
                                       rating INT CHECK (rating BETWEEN 1 AND 5),
    comment TEXT,
    review_date DATE DEFAULT (CURDATE()),
    is_moderated BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (book_id) REFERENCES books(book_id) ON DELETE CASCADE,
    FOREIGN KEY (reader_id) REFERENCES readers(reader_id) ON DELETE CASCADE
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 6. ИНДЕКСЫ ДЛЯ УСКОРЕНИЯ ЗАПРОСОВ
-- ============================================================
CREATE INDEX idx_books_title ON books(title);
CREATE INDEX idx_books_genre ON books(genre);
CREATE INDEX idx_readers_email ON readers(email);
CREATE INDEX idx_loans_status ON loans(status);
CREATE INDEX idx_loans_due_date ON loans(due_date);

-- ============================================================
-- 7. ВСТАВКА ТЕСТОВЫХ ДАННЫХ (минимум 5 записей в каждой)
-- ============================================================

-- Добавляем авторов
INSERT INTO authors (first_name, last_name, birth_year, country) VALUES
                                                                     ('Джордж', 'Оруэлл', 1903, 'Великобритания'),
                                                                     ('Михаил', 'Булгаков', 1891, 'Россия'),
                                                                     ('Фёдор', 'Достоевский', 1821, 'Россия'),
                                                                     ('Джоан', 'Роулинг', 1965, 'Великобритания'),
                                                                     ('Лев', 'Толстой', 1828, 'Россия'),
                                                                     ('Антуан', 'де Сент-Экзюпери', 1900, 'Франция');

-- Добавляем книги
INSERT INTO books (title, author_id, genre, publication_year, isbn, total_copies, available_copies, description) VALUES
                                                                                                                     ('1984', 1, 'Антиутопия', 1949, '978-5-17-118922-0', 5, 3, 'Классический роман-антиутопия о тоталитарном обществе.'),
                                                                                                                     ('Мастер и Маргарита', 2, 'Роман', 1967, '978-5-04-118923-7', 4, 2, 'Гениальный роман Михаила Булгакова.'),
                                                                                                                     ('Преступление и наказание', 3, 'Роман', 1866, '978-5-04-118924-4', 3, 1, 'Роман о преступлении и моральных муках.'),
                                                                                                                     ('Гарри Поттер и философский камень', 4, 'Фэнтези', 1997, '978-5-04-118925-1', 6, 4, 'Первая книга о юном волшебнике.'),
                                                                                                                     ('Война и мир', 5, 'Эпопея', 1869, '978-5-04-118926-8', 2, 0, 'Масштабное произведение о судьбах людей.'),
                                                                                                                     ('Маленький принц', 6, 'Философская сказка', 1943, '978-5-04-118927-5', 7, 7, 'Философская сказка о любви и дружбе.');

-- Добавляем читателей
INSERT INTO readers (first_name, last_name, middle_name, birth_date, phone, email, address) VALUES
                                                                                                ('Анна', 'Кузнецова', 'Сергеевна', '1998-05-12', '+7-913-555-10-20', 'anna@mail.ru', 'г. Томск, ул. Пушкина, 1'),
                                                                                                ('Елена', 'Морозова', 'Ивановна', '1985-11-03', '+7-913-555-30-40', 'elena@mail.ru', 'г. Томск, ул. Ленина, 15'),
                                                                                                ('Дмитрий', 'Соколов', 'Алексеевич', '2000-07-22', '+7-913-555-50-60', 'dmitry@mail.ru', 'г. Томск, ул. Советская, 8'),
                                                                                                ('Ольга', 'Петрова', 'Владимировна', '1992-02-14', '+7-913-555-70-80', 'olga@mail.ru', 'г. Томск, ул. Кирова, 23'),
                                                                                                ('Иван', 'Смирнов', 'Петрович', '1978-09-30', '+7-913-555-90-00', 'ivan@mail.ru', 'г. Томск, ул. Чехова, 7');

-- Добавляем выдачу книг
INSERT INTO loans (book_id, reader_id, loan_date, due_date, return_date, status) VALUES
                                                                                     (1, 1, '2026-06-01', '2026-06-30', NULL, 'active'),
                                                                                     (2, 2, '2026-06-05', '2026-07-05', NULL, 'active'),
                                                                                     (3, 3, '2026-05-20', '2026-06-19', NULL, 'overdue'),
                                                                                     (4, 4, '2026-06-10', '2026-07-10', NULL, 'active'),
                                                                                     (5, 5, '2026-05-15', '2026-06-14', '2026-06-12', 'returned'),
                                                                                     (1, 2, '2026-06-12', '2026-07-12', NULL, 'active');

-- Добавляем отзывы
INSERT INTO reviews (book_id, reader_id, rating, comment, review_date, is_moderated) VALUES
                                                                                         (1, 1, 5, 'Невероятная книга! Прочитал на одном дыхании.', '2026-06-10', TRUE),
                                                                                         (2, 2, 5, 'Один из лучших романов, которые я читала.', '2026-06-08', TRUE),
                                                                                         (3, 3, 4, 'Сильное произведение, но очень тяжёлое.', '2026-05-25', TRUE),
                                                                                         (4, 4, 5, 'Волшебная книга для детей и взрослых!', '2026-06-15', FALSE),
                                                                                         (1, 5, 3, 'Интересно, но немного депрессивно.', '2026-06-05', TRUE);

-- ============================================================
-- 8. СОЗДАЁМ ФУНКЦИЮ (возвращает таблицу с динамическим набором столбцов)
--    Функция показывает книги с количеством отзывов и средним рейтингом
-- ============================================================
DELIMITER //

CREATE OR REPLACE FUNCTION get_book_rating_stats()
RETURNS TABLE (
    book_title VARCHAR(200),
    author_name VARCHAR(100),
    total_reviews INT,
    avg_rating DECIMAL(3,2),
    available_copies INT
)
READS SQL DATA
BEGIN
RETURN QUERY
SELECT
    b.title,
    CONCAT(a.first_name, ' ', a.last_name) AS author_name,
    COUNT(r.review_id) AS total_reviews,
    COALESCE(ROUND(AVG(r.rating), 2), 0) AS avg_rating,
    b.available_copies
FROM books b
         INNER JOIN authors a ON b.author_id = a.author_id
         LEFT JOIN reviews r ON b.book_id = r.book_id
GROUP BY b.book_id, b.title, a.first_name, a.last_name, b.available_copies
ORDER BY avg_rating DESC;
END //

DELIMITER ;

-- ============================================================
-- 9. ТРИГГЕР auth_del (выводит информацию о попытках удаления)
--    Логирует удаление записей из таблицы books
-- ============================================================
CREATE TABLE IF NOT EXISTS delete_log (
                                          log_id INT AUTO_INCREMENT PRIMARY KEY,
                                          table_name VARCHAR(50),
    deleted_id INT,
    deleted_data JSON,
    deleted_by VARCHAR(50),
    delete_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    );

DELIMITER //

CREATE TRIGGER auth_del
    BEFORE DELETE ON books
    FOR EACH ROW
BEGIN
    INSERT INTO delete_log (table_name, deleted_id, deleted_data, deleted_by)
    VALUES (
               'books',
               OLD.book_id,
               JSON_OBJECT(
                       'title', OLD.title,
                       'author_id', OLD.author_id,
                       'isbn', OLD.isbn,
                       'total_copies', OLD.total_copies
               ),
               USER()
           );
END //

DELIMITER ;

-- ============================================================
-- 10. ТРИГГЕР для INSERT и UPDATE (запрещает изменения для конкретного значения)
--     Запрещает изменять книгу с ISBN '978-5-04-118922-0' (1984)
-- ============================================================
DELIMITER //

CREATE TRIGGER prevent_book_modification
    BEFORE UPDATE ON books
    FOR EACH ROW
BEGIN
    IF OLD.isbn = '978-5-04-118922-0' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '❌ Изменение книги "1984" запрещено!';
END IF;
END //

CREATE TRIGGER prevent_book_insert
    BEFORE INSERT ON books
    FOR EACH ROW
BEGIN
    IF NEW.isbn = '978-5-04-118922-0' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '❌ Вставка дубликата книги "1984" запрещена!';
END IF;
END //

DELIMITER ;

-- ============================================================
-- 11. УПРАВЛЕНИЕ ПОЛЬЗОВАТЕЛЯМИ И ДОСТУПОМ
-- ============================================================

-- Создаём учётную запись SQL-сервера
-- (замените 'secure_password' на свой надёжный пароль)
CREATE USER IF NOT EXISTS 'library_admin'@'localhost'
IDENTIFIED BY 'secure_password_123';

-- Включаем учётную запись в фиксированную роль сервера
GRANT SELECT, INSERT, UPDATE, DELETE ON library_db.* TO 'library_admin'@'localhost';

-- Создаём новую пользовательскую роль базы данных
CREATE ROLE IF NOT EXISTS 'library_reader_role';

-- Назначаем права для роли (только чтение)
GRANT SELECT ON library_db.books TO 'library_reader_role';
GRANT SELECT ON library_db.authors TO 'library_reader_role';
GRANT SELECT ON library_db.readers TO 'library_reader_role';
GRANT SELECT ON library_db.loans TO 'library_reader_role';
GRANT SELECT ON library_db.reviews TO 'library_reader_role';

-- Создаём пользователя для Windows-учетной записи (условно)
-- В MySQL нет прямого аналога Windows-аутентификации, создаём обычного пользователя
CREATE USER IF NOT EXISTS 'windows_user'@'localhost'
IDENTIFIED BY 'windows_pass_456';

-- Назначаем созданную роль
GRANT 'library_reader_role' TO 'windows_user'@'localhost';

-- Применяем изменения
FLUSH PRIVILEGES;

-- ============================================================
-- 12. ЭКСПОРТ ДАННЫХ (внешний скрипт, пример команды)
--     В MySQL Workbench: Server → Data Export
--     Или через командную строку:
--     mysqldump -u root -p library_db > library_backup.sql
-- ============================================================

-- ============================================================
-- 13. ИМПОРТ ДАННЫХ
--     mysql -u root -p library_db < library_backup.sql
-- ============================================================

-- ============================================================
-- 14. РЕЗЕРВНОЕ КОПИРОВАНИЕ И ВОССТАНОВЛЕНИЕ
--     Резервное копирование:
--     mysqldump -u root -p --single-transaction library_db > library_full_backup.sql
--
--     Восстановление в новую БД:
--     CREATE DATABASE library_restored;
--     mysql -u root -p library_restored < library_full_backup.sql
-- ============================================================

-- ============================================================
-- 15. ПРОВЕРОЧНЫЕ ЗАПРОСЫ
-- ============================================================

-- Посмотреть все книги с авторами
SELECT
    b.title AS 'Книга',
    CONCAT(a.first_name, ' ', a.last_name) AS 'Автор',
    b.genre AS 'Жанр',
    b.publication_year AS 'Год',
    b.available_copies AS 'Доступно'
FROM books b
         INNER JOIN authors a ON b.author_id = a.author_id
ORDER BY b.title;

-- Посмотреть активные выдачи
SELECT
    CONCAT(r.first_name, ' ', r.last_name) AS 'Читатель',
    b.title AS 'Книга',
    l.loan_date AS 'Дата выдачи',
    l.due_date AS 'Срок возврата',
    CASE
        WHEN l.return_date IS NULL AND l.due_date < CURDATE() THEN 'Просрочена'
        WHEN l.return_date IS NULL THEN 'На руках'
        ELSE 'Возвращена'
        END AS 'Статус'
FROM loans l
         INNER JOIN books b ON l.book_id = b.book_id
         INNER JOIN readers r ON l.reader_id = r.reader_id
ORDER BY l.loan_date DESC;

-- Топ-5 книг по количеству выдач
SELECT
    b.title AS 'Книга',
    COUNT(l.loan_id) AS 'Количество выдач'
FROM books b
         LEFT JOIN loans l ON b.book_id = l.book_id
GROUP BY b.book_id
ORDER BY COUNT(l.loan_id) DESC
    LIMIT 5;

-- ============================================================
-- 16. ГОТОВО! БАЗА ДАННЫХ СОЗДАНА
-- ============================================================