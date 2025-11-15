BEGIN;

CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE IF NOT EXISTS user_types (
    user_type_id SERIAL PRIMARY KEY,
    name TEXT UNIQUE NOT NULL
);

CREATE TABLE IF NOT EXISTS users (
    user_id SERIAL PRIMARY KEY,
    login TEXT UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    user_type_id INTEGER NOT NULL REFERENCES user_types(user_type_id) ON DELETE RESTRICT,
    registered_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS card_categories (
    category_id SERIAL PRIMARY KEY,
    image_path TEXT NOT NULL,
    name TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS languages (
    language_id SERIAL PRIMARY KEY,
    name TEXT UNIQUE NOT NULL
);

CREATE TABLE IF NOT EXISTS english_words (
    word_id SERIAL PRIMARY KEY,
    word_ru TEXT NOT NULL,
    word_en TEXT NOT NULL,
    hint TEXT,
    category_id INTEGER NOT NULL REFERENCES card_categories(category_id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS spanish_words (
    word_id SERIAL PRIMARY KEY,
    word_ru TEXT NOT NULL,
    word_es TEXT NOT NULL,
    hint TEXT,
    category_id INTEGER NOT NULL REFERENCES card_categories(category_id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS french_words (
    word_id SERIAL PRIMARY KEY,
    word_ru TEXT NOT NULL,
    word_fr TEXT NOT NULL,
    hint TEXT,
    category_id INTEGER NOT NULL REFERENCES card_categories(category_id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS stats (
    stat_id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    category_id INTEGER NOT NULL REFERENCES card_categories(category_id) ON DELETE CASCADE,
    language_id INTEGER NOT NULL REFERENCES languages(language_id) ON DELETE CASCADE,
    score INTEGER NOT NULL,
    completed_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

INSERT INTO user_types (name) VALUES
    ('Администратор'),
    ('Клиент')
ON CONFLICT (name) DO NOTHING;

INSERT INTO users (login, password_hash, user_type_id)
SELECT 'admin', 'Admin123!', ut.user_type_id
FROM user_types ut WHERE ut.name = 'Администратор'
ON CONFLICT (login) DO NOTHING;

INSERT INTO users (login, password_hash, user_type_id)
SELECT 'client', 'Client456?', ut.user_type_id
FROM user_types ut WHERE ut.name = 'Клиент'
ON CONFLICT (login) DO NOTHING;

INSERT INTO card_categories (name, image_path)
SELECT 'Животные', 'assets/images/rhinoceros.png'
WHERE NOT EXISTS (SELECT 1 FROM card_categories WHERE name = 'Животные');

INSERT INTO card_categories (name, image_path)
SELECT 'Цвета', 'assets/images/colors.png'
WHERE NOT EXISTS (SELECT 1 FROM card_categories WHERE name = 'Цвета');

INSERT INTO card_categories (name, image_path)
SELECT 'Компьютер', 'assets/images/computer.png'
WHERE NOT EXISTS (SELECT 1 FROM card_categories WHERE name = 'Компьютер');

INSERT INTO card_categories (name, image_path)
SELECT 'Инструменты', 'assets/images/tools.png'
WHERE NOT EXISTS (SELECT 1 FROM card_categories WHERE name = 'Инструменты');

INSERT INTO english_words (word_ru, word_en, category_id)
SELECT 
    'Слон',
    'Elephant',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Животные'
AND NOT EXISTS (
    SELECT 1 FROM english_words ew 
    WHERE ew.word_ru = 'Слон' AND ew.word_en = 'Elephant' 
    AND ew.category_id = cc.category_id
);

INSERT INTO english_words (word_ru, word_en, category_id)
SELECT 
    'Крыса',
    'Rat',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Животные'
AND NOT EXISTS (
    SELECT 1 FROM english_words ew 
    WHERE ew.word_ru = 'Крыса' AND ew.word_en = 'Rat' 
    AND ew.category_id = cc.category_id
);

INSERT INTO english_words (word_ru, word_en, category_id)
SELECT 
    'Обезьяна',
    'Monkey',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Животные'
AND NOT EXISTS (
    SELECT 1 FROM english_words ew 
    WHERE ew.word_ru = 'Обезьяна' AND ew.word_en = 'Monkey' 
    AND ew.category_id = cc.category_id
);

INSERT INTO english_words (word_ru, word_en, category_id)
SELECT 
    'Свинья',
    'Pig',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Животные'
AND NOT EXISTS (
    SELECT 1 FROM english_words ew 
    WHERE ew.word_ru = 'Свинья' AND ew.word_en = 'Pig' 
    AND ew.category_id = cc.category_id
);

INSERT INTO english_words (word_ru, word_en, category_id)
SELECT 
    'Кот',
    'Cat',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Животные'
AND NOT EXISTS (
    SELECT 1 FROM english_words ew 
    WHERE ew.word_ru = 'Кот' AND ew.word_en = 'Cat' 
    AND ew.category_id = cc.category_id
);

INSERT INTO spanish_words (word_ru, word_es, category_id)
SELECT 
    'Кот',
    'Gato',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Животные'
AND NOT EXISTS (
    SELECT 1 FROM spanish_words sw 
    WHERE sw.word_ru = 'Кот' AND sw.word_es = 'Gato' 
    AND sw.category_id = cc.category_id
);

INSERT INTO spanish_words (word_ru, word_es, category_id)
SELECT 
    'Слон',
    'Elefante',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Животные'
AND NOT EXISTS (
    SELECT 1 FROM spanish_words sw 
    WHERE sw.word_ru = 'Слон' AND sw.word_es = 'Elefante' 
    AND sw.category_id = cc.category_id
);

INSERT INTO spanish_words (word_ru, word_es, category_id)
SELECT 
    'Крыса',
    'Rata',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Животные'
AND NOT EXISTS (
    SELECT 1 FROM spanish_words sw 
    WHERE sw.word_ru = 'Крыса' AND sw.word_es = 'Rata' 
    AND sw.category_id = cc.category_id
);

INSERT INTO spanish_words (word_ru, word_es, category_id)
SELECT 
    'Обезьяна',
    'Mono',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Животные'
AND NOT EXISTS (
    SELECT 1 FROM spanish_words sw 
    WHERE sw.word_ru = 'Обезьяна' AND sw.word_es = 'Mono' 
    AND sw.category_id = cc.category_id
);

INSERT INTO spanish_words (word_ru, word_es, category_id)
SELECT 
    'Свинья',
    'Cerdo',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Животные'
AND NOT EXISTS (
    SELECT 1 FROM spanish_words sw 
    WHERE sw.word_ru = 'Свинья' AND sw.word_es = 'Cerdo' 
    AND sw.category_id = cc.category_id
);

INSERT INTO french_words (word_ru, word_fr, category_id)
SELECT 
    'Кот',
    'Chat',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Животные'
AND NOT EXISTS (
    SELECT 1 FROM french_words fw 
    WHERE fw.word_ru = 'Кот' AND fw.word_fr = 'Chat' 
    AND fw.category_id = cc.category_id
);

INSERT INTO french_words (word_ru, word_fr, category_id)
SELECT 
    'Слон',
    'Éléphant',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Животные'
AND NOT EXISTS (
    SELECT 1 FROM french_words fw 
    WHERE fw.word_ru = 'Слон' AND fw.word_fr = 'Éléphant' 
    AND fw.category_id = cc.category_id
);

INSERT INTO french_words (word_ru, word_fr, category_id)
SELECT 
    'Крыса',
    'Rat',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Животные'
AND NOT EXISTS (
    SELECT 1 FROM french_words fw 
    WHERE fw.word_ru = 'Крыса' AND fw.word_fr = 'Rat' 
    AND fw.category_id = cc.category_id
);

INSERT INTO french_words (word_ru, word_fr, category_id)
SELECT 
    'Обезьяна',
    'Singe',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Животные'
AND NOT EXISTS (
    SELECT 1 FROM french_words fw 
    WHERE fw.word_ru = 'Обезьяна' AND fw.word_fr = 'Singe' 
    AND fw.category_id = cc.category_id
);

INSERT INTO french_words (word_ru, word_fr, category_id)
SELECT 
    'Свинья',
    'Cochon',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Животные'
AND NOT EXISTS (
    SELECT 1 FROM french_words fw 
    WHERE fw.word_ru = 'Свинья' AND fw.word_fr = 'Cochon' 
    AND fw.category_id = cc.category_id
);

INSERT INTO english_words (word_ru, word_en, category_id)
SELECT 
    'Красный',
    'Red',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Цвета'
AND NOT EXISTS (
    SELECT 1 FROM english_words ew 
    WHERE ew.word_ru = 'Красный' AND ew.word_en = 'Red' 
    AND ew.category_id = cc.category_id
);

INSERT INTO english_words (word_ru, word_en, category_id)
SELECT 
    'Синий',
    'Blue',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Цвета'
AND NOT EXISTS (
    SELECT 1 FROM english_words ew 
    WHERE ew.word_ru = 'Синий' AND ew.word_en = 'Blue' 
    AND ew.category_id = cc.category_id
);

INSERT INTO english_words (word_ru, word_en, category_id)
SELECT 
    'Зелёный',
    'Green',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Цвета'
AND NOT EXISTS (
    SELECT 1 FROM english_words ew 
    WHERE ew.word_ru = 'Зелёный' AND ew.word_en = 'Green' 
    AND ew.category_id = cc.category_id
);

INSERT INTO english_words (word_ru, word_en, category_id)
SELECT 
    'Жёлтый',
    'Yellow',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Цвета'
AND NOT EXISTS (
    SELECT 1 FROM english_words ew 
    WHERE ew.word_ru = 'Жёлтый' AND ew.word_en = 'Yellow' 
    AND ew.category_id = cc.category_id
);

INSERT INTO english_words (word_ru, word_en, category_id)
SELECT 
    'Чёрный',
    'Black',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Цвета'
AND NOT EXISTS (
    SELECT 1 FROM english_words ew 
    WHERE ew.word_ru = 'Чёрный' AND ew.word_en = 'Black' 
    AND ew.category_id = cc.category_id
);

INSERT INTO spanish_words (word_ru, word_es, category_id)
SELECT 
    'Чёрный',
    'Negro',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Цвета'
AND NOT EXISTS (
    SELECT 1 FROM spanish_words sw 
    WHERE sw.word_ru = 'Чёрный' AND sw.word_es = 'Negro' 
    AND sw.category_id = cc.category_id
);

INSERT INTO spanish_words (word_ru, word_es, category_id)
SELECT 
    'Красный',
    'Rojo',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Цвета'
AND NOT EXISTS (
    SELECT 1 FROM spanish_words sw 
    WHERE sw.word_ru = 'Красный' AND sw.word_es = 'Rojo' 
    AND sw.category_id = cc.category_id
);

INSERT INTO spanish_words (word_ru, word_es, category_id)
SELECT 
    'Синий',
    'Azul',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Цвета'
AND NOT EXISTS (
    SELECT 1 FROM spanish_words sw 
    WHERE sw.word_ru = 'Синий' AND sw.word_es = 'Azul' 
    AND sw.category_id = cc.category_id
);

INSERT INTO spanish_words (word_ru, word_es, category_id)
SELECT 
    'Зелёный',
    'Verde',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Цвета'
AND NOT EXISTS (
    SELECT 1 FROM spanish_words sw 
    WHERE sw.word_ru = 'Зелёный' AND sw.word_es = 'Verde' 
    AND sw.category_id = cc.category_id
);

INSERT INTO spanish_words (word_ru, word_es, category_id)
SELECT 
    'Жёлтый',
    'Amarillo',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Цвета'
AND NOT EXISTS (
    SELECT 1 FROM spanish_words sw 
    WHERE sw.word_ru = 'Жёлтый' AND sw.word_es = 'Amarillo' 
    AND sw.category_id = cc.category_id
);

INSERT INTO french_words (word_ru, word_fr, category_id)
SELECT 
    'Чёрный',
    'Noir',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Цвета'
AND NOT EXISTS (
    SELECT 1 FROM french_words fw 
    WHERE fw.word_ru = 'Чёрный' AND fw.word_fr = 'Noir' 
    AND fw.category_id = cc.category_id
);

INSERT INTO french_words (word_ru, word_fr, category_id)
SELECT 
    'Красный',
    'Rouge',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Цвета'
AND NOT EXISTS (
    SELECT 1 FROM french_words fw 
    WHERE fw.word_ru = 'Красный' AND fw.word_fr = 'Rouge' 
    AND fw.category_id = cc.category_id
);

INSERT INTO french_words (word_ru, word_fr, category_id)
SELECT 
    'Синий',
    'Bleu',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Цвета'
AND NOT EXISTS (
    SELECT 1 FROM french_words fw 
    WHERE fw.word_ru = 'Синий' AND fw.word_fr = 'Bleu' 
    AND fw.category_id = cc.category_id
);

INSERT INTO french_words (word_ru, word_fr, category_id)
SELECT 
    'Зелёный',
    'Vert',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Цвета'
AND NOT EXISTS (
    SELECT 1 FROM french_words fw 
    WHERE fw.word_ru = 'Зелёный' AND fw.word_fr = 'Vert' 
    AND fw.category_id = cc.category_id
);

INSERT INTO french_words (word_ru, word_fr, category_id)
SELECT 
    'Жёлтый',
    'Jaune',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Цвета'
AND NOT EXISTS (
    SELECT 1 FROM french_words fw 
    WHERE fw.word_ru = 'Жёлтый' AND fw.word_fr = 'Jaune' 
    AND fw.category_id = cc.category_id
);

INSERT INTO english_words (word_ru, word_en, category_id)
SELECT 
    'Клавиатура',
    'Keyboard',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Компьютер'
AND NOT EXISTS (
    SELECT 1 FROM english_words ew 
    WHERE ew.word_ru = 'Клавиатура' AND ew.word_en = 'Keyboard' 
    AND ew.category_id = cc.category_id
);

INSERT INTO english_words (word_ru, word_en, category_id)
SELECT 
    'Монитор',
    'Monitor',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Компьютер'
AND NOT EXISTS (
    SELECT 1 FROM english_words ew 
    WHERE ew.word_ru = 'Монитор' AND ew.word_en = 'Monitor' 
    AND ew.category_id = cc.category_id
);

INSERT INTO english_words (word_ru, word_en, category_id)
SELECT 
    'Процессор',
    'Processor',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Компьютер'
AND NOT EXISTS (
    SELECT 1 FROM english_words ew 
    WHERE ew.word_ru = 'Процессор' AND ew.word_en = 'Processor' 
    AND ew.category_id = cc.category_id
);

INSERT INTO english_words (word_ru, word_en, category_id)
SELECT 
    'Мышь',
    'Mouse',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Компьютер'
AND NOT EXISTS (
    SELECT 1 FROM english_words ew 
    WHERE ew.word_ru = 'Мышь' AND ew.word_en = 'Mouse' 
    AND ew.category_id = cc.category_id
);

INSERT INTO english_words (word_ru, word_en, category_id)
SELECT 
    'Принтер',
    'Printer',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Компьютер'
AND NOT EXISTS (
    SELECT 1 FROM english_words ew 
    WHERE ew.word_ru = 'Принтер' AND ew.word_en = 'Printer' 
    AND ew.category_id = cc.category_id
);

INSERT INTO spanish_words (word_ru, word_es, category_id)
SELECT 
    'Процессор',
    'Procesador',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Компьютер'
AND NOT EXISTS (
    SELECT 1 FROM spanish_words sw 
    WHERE sw.word_ru = 'Процессор' AND sw.word_es = 'Procesador' 
    AND sw.category_id = cc.category_id
);

INSERT INTO spanish_words (word_ru, word_es, category_id)
SELECT 
    'Клавиатура',
    'Teclado',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Компьютер'
AND NOT EXISTS (
    SELECT 1 FROM spanish_words sw 
    WHERE sw.word_ru = 'Клавиатура' AND sw.word_es = 'Teclado' 
    AND sw.category_id = cc.category_id
);

INSERT INTO spanish_words (word_ru, word_es, category_id)
SELECT 
    'Монитор',
    'Monitor',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Компьютер'
AND NOT EXISTS (
    SELECT 1 FROM spanish_words sw 
    WHERE sw.word_ru = 'Монитор' AND sw.word_es = 'Monitor' 
    AND sw.category_id = cc.category_id
);

INSERT INTO spanish_words (word_ru, word_es, category_id)
SELECT 
    'Мышь',
    'Ratón',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Компьютер'
AND NOT EXISTS (
    SELECT 1 FROM spanish_words sw 
    WHERE sw.word_ru = 'Мышь' AND sw.word_es = 'Ratón' 
    AND sw.category_id = cc.category_id
);

INSERT INTO spanish_words (word_ru, word_es, category_id)
SELECT 
    'Принтер',
    'Impresora',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Компьютер'
AND NOT EXISTS (
    SELECT 1 FROM spanish_words sw 
    WHERE sw.word_ru = 'Принтер' AND sw.word_es = 'Impresora' 
    AND sw.category_id = cc.category_id
);

INSERT INTO french_words (word_ru, word_fr, category_id)
SELECT 
    'Процессор',
    'Processeur',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Компьютер'
AND NOT EXISTS (
    SELECT 1 FROM french_words fw 
    WHERE fw.word_ru = 'Процессор' AND fw.word_fr = 'Processeur' 
    AND fw.category_id = cc.category_id
);

INSERT INTO french_words (word_ru, word_fr, category_id)
SELECT 
    'Клавиатура',
    'Clavier',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Компьютер'
AND NOT EXISTS (
    SELECT 1 FROM french_words fw 
    WHERE fw.word_ru = 'Клавиатура' AND fw.word_fr = 'Clavier' 
    AND fw.category_id = cc.category_id
);

INSERT INTO french_words (word_ru, word_fr, category_id)
SELECT 
    'Монитор',
    'Moniteur',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Компьютер'
AND NOT EXISTS (
    SELECT 1 FROM french_words fw 
    WHERE fw.word_ru = 'Монитор' AND fw.word_fr = 'Moniteur' 
    AND fw.category_id = cc.category_id
);

INSERT INTO french_words (word_ru, word_fr, category_id)
SELECT 
    'Мышь',
    'Souris',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Компьютер'
AND NOT EXISTS (
    SELECT 1 FROM french_words fw 
    WHERE fw.word_ru = 'Мышь' AND fw.word_fr = 'Souris' 
    AND fw.category_id = cc.category_id
);

INSERT INTO french_words (word_ru, word_fr, category_id)
SELECT 
    'Принтер',
    'Imprimante',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Компьютер'
AND NOT EXISTS (
    SELECT 1 FROM french_words fw 
    WHERE fw.word_ru = 'Принтер' AND fw.word_fr = 'Imprimante' 
    AND fw.category_id = cc.category_id
);

INSERT INTO english_words (word_ru, word_en, category_id)
SELECT 
    'Молоток',
    'Hammer',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Инструменты'
AND NOT EXISTS (
    SELECT 1 FROM english_words ew 
    WHERE ew.word_ru = 'Молоток' AND ew.word_en = 'Hammer' 
    AND ew.category_id = cc.category_id
);

INSERT INTO english_words (word_ru, word_en, category_id)
SELECT 
    'Отвёртка',
    'Screwdriver',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Инструменты'
AND NOT EXISTS (
    SELECT 1 FROM english_words ew 
    WHERE ew.word_ru = 'Отвёртка' AND ew.word_en = 'Screwdriver' 
    AND ew.category_id = cc.category_id
);

INSERT INTO english_words (word_ru, word_en, category_id)
SELECT 
    'Пила',
    'Saw',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Инструменты'
AND NOT EXISTS (
    SELECT 1 FROM english_words ew 
    WHERE ew.word_ru = 'Пила' AND ew.word_en = 'Saw' 
    AND ew.category_id = cc.category_id
);

INSERT INTO english_words (word_ru, word_en, category_id)
SELECT 
    'Гаечный ключ',
    'Wrench',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Инструменты'
AND NOT EXISTS (
    SELECT 1 FROM english_words ew 
    WHERE ew.word_ru = 'Гаечный ключ' AND ew.word_en = 'Wrench' 
    AND ew.category_id = cc.category_id
);

INSERT INTO english_words (word_ru, word_en, category_id)
SELECT 
    'Плоскогубцы',
    'Pliers',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Инструменты'
AND NOT EXISTS (
    SELECT 1 FROM english_words ew 
    WHERE ew.word_ru = 'Плоскогубцы' AND ew.word_en = 'Pliers' 
    AND ew.category_id = cc.category_id
);

INSERT INTO spanish_words (word_ru, word_es, category_id)
SELECT 
    'Молоток',
    'Martillo',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Инструменты'
AND NOT EXISTS (
    SELECT 1 FROM spanish_words sw 
    WHERE sw.word_ru = 'Молоток' AND sw.word_es = 'Martillo' 
    AND sw.category_id = cc.category_id
);

INSERT INTO spanish_words (word_ru, word_es, category_id)
SELECT 
    'Отвёртка',
    'Destornillador',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Инструменты'
AND NOT EXISTS (
    SELECT 1 FROM spanish_words sw 
    WHERE sw.word_ru = 'Отвёртка' AND sw.word_es = 'Destornillador' 
    AND sw.category_id = cc.category_id
);

INSERT INTO spanish_words (word_ru, word_es, category_id)
SELECT 
    'Пила',
    'Sierra',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Инструменты'
AND NOT EXISTS (
    SELECT 1 FROM spanish_words sw 
    WHERE sw.word_ru = 'Пила' AND sw.word_es = 'Sierra' 
    AND sw.category_id = cc.category_id
);

INSERT INTO spanish_words (word_ru, word_es, category_id)
SELECT 
    'Гаечный ключ',
    'Llave',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Инструменты'
AND NOT EXISTS (
    SELECT 1 FROM spanish_words sw 
    WHERE sw.word_ru = 'Гаечный ключ' AND sw.word_es = 'Llave' 
    AND sw.category_id = cc.category_id
);

INSERT INTO spanish_words (word_ru, word_es, category_id)
SELECT 
    'Плоскогубцы',
    'Alicates',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Инструменты'
AND NOT EXISTS (
    SELECT 1 FROM spanish_words sw 
    WHERE sw.word_ru = 'Плоскогубцы' AND sw.word_es = 'Alicates' 
    AND sw.category_id = cc.category_id
);

INSERT INTO french_words (word_ru, word_fr, category_id)
SELECT 
    'Молоток',
    'Marteau',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Инструменты'
AND NOT EXISTS (
    SELECT 1 FROM french_words fw 
    WHERE fw.word_ru = 'Молоток' AND fw.word_fr = 'Marteau' 
    AND fw.category_id = cc.category_id
);

INSERT INTO french_words (word_ru, word_fr, category_id)
SELECT 
    'Отвёртка',
    'Tournevis',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Инструменты'
AND NOT EXISTS (
    SELECT 1 FROM french_words fw 
    WHERE fw.word_ru = 'Отвёртка' AND fw.word_fr = 'Tournevis' 
    AND fw.category_id = cc.category_id
);

INSERT INTO french_words (word_ru, word_fr, category_id)
SELECT 
    'Пила',
    'Scie',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Инструменты'
AND NOT EXISTS (
    SELECT 1 FROM french_words fw 
    WHERE fw.word_ru = 'Пила' AND fw.word_fr = 'Scie' 
    AND fw.category_id = cc.category_id
);

INSERT INTO french_words (word_ru, word_fr, category_id)
SELECT 
    'Гаечный ключ',
    'Clé',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Инструменты'
AND NOT EXISTS (
    SELECT 1 FROM french_words fw 
    WHERE fw.word_ru = 'Гаечный ключ' AND fw.word_fr = 'Clé' 
    AND fw.category_id = cc.category_id
);

INSERT INTO french_words (word_ru, word_fr, category_id)
SELECT 
    'Плоскогубцы',
    'Pince',
    cc.category_id
FROM card_categories cc WHERE cc.name = 'Инструменты'
AND NOT EXISTS (
    SELECT 1 FROM french_words fw 
    WHERE fw.word_ru = 'Плоскогубцы' AND fw.word_fr = 'Pince' 
    AND fw.category_id = cc.category_id
);

INSERT INTO languages (name) VALUES
    ('Английский'),
    ('Испанский'),
    ('Французский')
ON CONFLICT (name) DO NOTHING;

select * from user_types;
select * from users;
select * from english_words;
select * from spanish_words;
select * from french_words;
select * from card_categories;
select * from languages;
select * from stats;