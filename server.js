const express = require('express');
const cors = require('cors');
const bcrypt = require('bcrypt');
const multer = require('multer');
const path = require('path');
const fs = require('fs');
require('dotenv').config();
const pool = require('./db');

const app = express();
const PORT = process.env.PORT || 3000;
const DEFAULT_USER_TYPE = 'Клиент';
const BCRYPT_ROUNDS = Number(process.env.BCRYPT_ROUNDS || 10);

app.use(cors());
app.use(express.json({ limit: '50mb' }));
app.use(express.urlencoded({ extended: true, limit: '50mb' }));

const uploadsDir = path.join(__dirname, 'mobile', 'assets', 'images');
app.use('/images', express.static(uploadsDir));
if (!fs.existsSync(uploadsDir)) {
  fs.mkdirSync(uploadsDir, { recursive: true });
}

const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, uploadsDir);
  },
  filename: (req, file, cb) => {
    const uniqueSuffix = Date.now() + '-' + Math.round(Math.random() * 1E9);
    const ext = path.extname(file.originalname);
    cb(null, 'category-' + uniqueSuffix + ext);
  }
});

const upload = multer({
  storage: storage,
  limits: { fileSize: 10 * 1024 * 1024 },
  fileFilter: (req, file, cb) => {
    const allowedExtensions = /\.(jpeg|jpg|png|gif|webp)$/i;
    const allowedMimeTypes = /^image\/(jpeg|jpg|png|gif|webp)$/i;
    
    const extname = allowedExtensions.test(path.extname(file.originalname));
    const mimetype = allowedMimeTypes.test(file.mimetype);
    
    if (mimetype || extname) {
      return cb(null, true);
    } else {
      cb(new Error('Только изображения разрешены (jpeg, jpg, png, gif, webp)'));
    }
  }
});

pool.on('connect', () => {
  console.log('Подключено к базе данных PostgreSQL');
});

pool.on('error', (err) => {
  console.error('Неожиданная ошибка на неактивном клиенте', err);
  process.exit(-1);
});

const responseError = (res, status, message) => {
  res.status(status).json({ success: false, message });
};

const fetchUserByLogin = async (login) => {
  const query = `
    SELECT u.user_id, u.login, u.password_hash, u.registered_at, ut.name AS user_type
    FROM users u
    JOIN user_types ut ON ut.user_type_id = u.user_type_id
    WHERE u.login = $1
  `;
  const result = await pool.query(query, [login]);
  return result.rows[0];
};

const ensureUserType = async (name) => {
  const found = await pool.query('SELECT user_type_id FROM user_types WHERE name = $1', [name]);
  if (found.rowCount > 0) {
    return found.rows[0].user_type_id;
  }
  const inserted = await pool.query('INSERT INTO user_types (name) VALUES ($1) RETURNING user_type_id', [name]);
  return inserted.rows[0].user_type_id;
};

const getAdminUserTypeName = async () => {
  const result = await pool.query('SELECT name FROM user_types WHERE name != $1 ORDER BY user_type_id LIMIT 1', [DEFAULT_USER_TYPE]);
  if (result.rowCount > 0) {
    return result.rows[0].name;
  }
  return null;
};

const getClientUserTypeName = () => {
  return DEFAULT_USER_TYPE;
};

const languageNameToKey = {
  'Английский': 'english',
  'Испанский': 'spanish',
  'Французский': 'french'
};

const languageKeyToName = {
  'english': 'Английский',
  'spanish': 'Испанский',
  'french': 'Французский'
};

const getLanguageKey = (languageName) => {
  return languageNameToKey[languageName] || null;
};

const getLanguageName = (languageKey) => {
  return languageKeyToName[languageKey] || null;
};

const getLanguageColumnName = (languageKey) => {
  const columnMap = {
    'english': 'word_en',
    'spanish': 'word_es',
    'french': 'word_fr'
  };
  return columnMap[languageKey] || null;
};

app.get('/', (req, res) => {
  res.json({ message: 'API Foreign Languages запущен' });
});

app.post('/api/register', async (req, res) => {
  try {
    const { login, password } = req.body;
    if (!login || !password) {
      return responseError(res, 400, 'Логин и пароль обязательны');
    }
    const existing = await fetchUserByLogin(login);
    if (existing) {
      return responseError(res, 409, 'Пользователь с таким логином уже существует');
    }
    const userTypeId = await ensureUserType(DEFAULT_USER_TYPE);
    const passwordHash = await bcrypt.hash(password, BCRYPT_ROUNDS);
    const insertQuery = `
      INSERT INTO users (login, password_hash, user_type_id)
      VALUES ($1, $2, $3)
      RETURNING user_id, login, registered_at
    `;
    const result = await pool.query(insertQuery, [login, passwordHash, userTypeId]);
    res.status(201).json({
      success: true,
      user: {
        id: result.rows[0].user_id,
        login: result.rows[0].login,
        userType: DEFAULT_USER_TYPE,
        registeredAt: result.rows[0].registered_at
      }
    });
  } catch (error) {
    console.error(error);
    responseError(res, 500, 'Ошибка при регистрации');
  }
});

app.post('/api/login', async (req, res) => {
  try {
    const { login, password } = req.body;
    if (!login || !password) {
      return responseError(res, 400, 'Логин и пароль обязательны');
    }
    const user = await fetchUserByLogin(login);
    if (!user) {
      return responseError(res, 401, 'Неверный логин или пароль');
    }
    let passwordMatches = false;
    if (user.password_hash && user.password_hash.startsWith('$2')) {
      passwordMatches = await bcrypt.compare(password, user.password_hash);
    } else {
      passwordMatches = user.password_hash === password;
    }
    if (!passwordMatches) {
      return responseError(res, 401, 'Неверный логин или пароль');
    }
    res.json({
      success: true,
      user: {
        id: user.user_id,
        login: user.login,
        userType: user.user_type,
        registeredAt: user.registered_at
      }
    });
  } catch (error) {
    console.error(error);
    responseError(res, 500, 'Ошибка при авторизации');
  }
});

app.get('/api/words', async (req, res) => {
  try {
    const { language, category } = req.query;
    if (!language || !category) {
      return responseError(res, 400, 'Язык и категория обязательны');
    }
    const languageName = getLanguageName(language);
    if (!languageName) {
      return responseError(res, 400, 'Неподдерживаемый язык');
    }
    const columnName = getLanguageColumnName(language);
    if (!columnName) {
      return responseError(res, 400, 'Неподдерживаемый язык');
    }
    const tableName = `${language}_words`;
    const query = `
      SELECT w.word_id, w.word_ru, w.${columnName} AS word_foreign, cc.name AS category_name
      FROM ${tableName} w
      JOIN card_categories cc ON cc.category_id = w.category_id
      WHERE cc.name = $1
      ORDER BY w.word_id
    `;
    const result = await pool.query(query, [category]);
    res.json({
      success: true,
      words: result.rows
    });
  } catch (error) {
    console.error(error);
    responseError(res, 500, 'Ошибка при получении слов');
  }
});

app.post('/api/stats', async (req, res) => {
  try {
    const { userId, language, category, score } = req.body;
    if (!userId || !language || !category || score === undefined) {
      return responseError(res, 400, 'Все поля обязательны');
    }

    const languageName = await getLanguageName(language);
    if (!languageName) {
      return responseError(res, 400, 'Язык не найден');
    }
    const languageQuery = await pool.query('SELECT language_id FROM languages WHERE name = $1', [languageName]);
    if (languageQuery.rowCount === 0) {
      return responseError(res, 400, 'Язык не найден');
    }
    const languageId = languageQuery.rows[0].language_id;

    const categoryQuery = await pool.query('SELECT category_id FROM card_categories WHERE name = $1', [category]);
    if (categoryQuery.rowCount === 0) {
      return responseError(res, 400, 'Категория не найдена');
    }
    const categoryId = categoryQuery.rows[0].category_id;

    const checkQuery = `
      SELECT stat_id FROM stats 
      WHERE user_id = $1 AND category_id = $2 AND language_id = $3
    `;
    const existing = await pool.query(checkQuery, [userId, categoryId, languageId]);
    
    if (existing.rowCount > 0) {
      const updateQuery = `
        UPDATE stats 
        SET score = $1, completed_at = NOW()
        WHERE user_id = $2 AND category_id = $3 AND language_id = $4
      `;
      await pool.query(updateQuery, [score, userId, categoryId, languageId]);
    } else {
      const insertQuery = `
        INSERT INTO stats (user_id, category_id, language_id, score, completed_at)
        VALUES ($1, $2, $3, $4, NOW())
      `;
      await pool.query(insertQuery, [userId, categoryId, languageId, score]);
    }
    
    res.json({ success: true });
  } catch (error) {
    console.error(error);
    responseError(res, 500, 'Ошибка при сохранении статистики');
  }
});

app.get('/api/stats', async (req, res) => {
  try {
    const { userId } = req.query;
    if (!userId) {
      return responseError(res, 400, 'userId обязателен');
    }

    const query = `
      SELECT 
        l.name AS language_name,
        l.language_id,
        cc.name AS category_name,
        cc.category_id,
        s.score,
        s.completed_at
      FROM stats s
      JOIN languages l ON l.language_id = s.language_id
      JOIN card_categories cc ON cc.category_id = s.category_id
      WHERE s.user_id = $1
      ORDER BY s.completed_at DESC
    `;
    
    const result = await pool.query(query, [userId]);
    
    for (const row of result.rows) {
      const langKey = getLanguageKey(row.language_name);
      if (!langKey) continue;
      
      const tableName = `${langKey}_words`;
      const countResult = await pool.query(
        `SELECT COUNT(*) as count FROM ${tableName} WHERE category_id = $1`,
        [row.category_id]
      );
      const currentMaxWords = parseInt(countResult.rows[0].count);
      
      if (row.score > currentMaxWords) {
        if (currentMaxWords > 0) {
          const updateQuery = `
            UPDATE stats 
            SET score = $1 
            WHERE user_id = $2 AND category_id = $3 AND language_id = $4 AND score > $1
          `;
          await pool.query(updateQuery, [currentMaxWords, userId, row.category_id, row.language_id]);
          row.score = currentMaxWords;
        } else {
          const deleteQuery = `
            DELETE FROM stats 
            WHERE user_id = $1 AND category_id = $2 AND language_id = $3
          `;
          await pool.query(deleteQuery, [userId, row.category_id, row.language_id]);
        }
      }
    }
    
    const updatedResult = await pool.query(query, [userId]);
    
    const statsMap = {};
    for (const row of updatedResult.rows) {
      const langKey = getLanguageKey(row.language_name);
      if (!langKey) continue;
      const key = `${langKey}_${row.category_name}`;
      
      if (!statsMap[key] || new Date(row.completed_at) > new Date(statsMap[key].completed_at)) {
        let wordCount = 0;
        const tableName = `${langKey}_words`;
        const countResult = await pool.query(
          `SELECT COUNT(*) as count FROM ${tableName} WHERE category_id = $1`,
          [row.category_id]
        );
        wordCount = parseInt(countResult.rows[0].count);
        
        statsMap[key] = {
          score: row.score,
          max: wordCount,
          completed_at: row.completed_at
        };
      }
    }
    
    res.json({ success: true, stats: statsMap });
  } catch (error) {
    console.error(error);
    responseError(res, 500, 'Ошибка при получении статистики');
  }
});

app.delete('/api/stats', async (req, res) => {
  try {
    const { userId, language, category } = req.body;
    if (!userId || !language || !category) {
      return responseError(res, 400, 'Все поля обязательны');
    }

    const languageName = getLanguageName(language);
    if (!languageName) {
      return responseError(res, 400, 'Язык не найден');
    }
    const languageQuery = await pool.query('SELECT language_id FROM languages WHERE name = $1', [languageName]);
    if (languageQuery.rowCount === 0) {
      return responseError(res, 400, 'Язык не найден');
    }
    const languageId = languageQuery.rows[0].language_id;

    const categoryQuery = await pool.query('SELECT category_id FROM card_categories WHERE name = $1', [category]);
    if (categoryQuery.rowCount === 0) {
      return responseError(res, 400, 'Категория не найдена');
    }
    const categoryId = categoryQuery.rows[0].category_id;

    const deleteQuery = `
      DELETE FROM stats 
      WHERE user_id = $1 AND category_id = $2 AND language_id = $3
    `;
    await pool.query(deleteQuery, [userId, categoryId, languageId]);
    
    res.json({ success: true });
  } catch (error) {
    console.error(error);
    responseError(res, 500, 'Ошибка при сбросе статистики');
  }
});

app.get('/api/languages', async (req, res) => {
  try {
    const result = await pool.query('SELECT language_id, name FROM languages ORDER BY language_id');
    const languages = result.rows.map(row => {
      const key = getLanguageKey(row.name);
      return {
        id: row.language_id,
        name: row.name,
        key: key || row.name.toLowerCase(),
      };
    });
    res.json({ success: true, languages });
  } catch (error) {
    console.error(error);
    responseError(res, 500, 'Ошибка при получении языков');
  }
});

app.get('/api/categories', async (req, res) => {
  try {
    const result = await pool.query('SELECT category_id, name, image_path FROM card_categories ORDER BY category_id');
    res.json({ success: true, categories: result.rows });
  } catch (error) {
    console.error(error);
    responseError(res, 500, 'Ошибка при получении категорий');
  }
});

app.get('/api/admin/words/:language', async (req, res) => {
  try {
    const { language } = req.params;
    const languageName = getLanguageName(language);
    if (!languageName) {
      return responseError(res, 400, 'Неподдерживаемый язык');
    }
    const columnName = getLanguageColumnName(language);
    if (!columnName) {
      return responseError(res, 400, 'Неподдерживаемый язык');
    }
    const tableName = `${language}_words`;
    const query = `
      SELECT w.word_id, w.word_ru, w.${columnName} AS word_foreign, cc.name AS category_name, cc.category_id
      FROM ${tableName} w
      JOIN card_categories cc ON cc.category_id = w.category_id
      ORDER BY w.word_id
    `;
    const result = await pool.query(query);
    res.json({ success: true, words: result.rows });
  } catch (error) {
    console.error(error);
    responseError(res, 500, 'Ошибка при получении слов');
  }
});

app.post('/api/admin/words/:language', async (req, res) => {
  try {
    const { language } = req.params;
    const { word_ru, word_foreign, category_id } = req.body;
    if (!word_ru || !word_foreign || !category_id) {
      return responseError(res, 400, 'Все поля обязательны');
    }
    const languageName = getLanguageName(language);
    if (!languageName) {
      return responseError(res, 400, 'Неподдерживаемый язык');
    }
    const columnName = getLanguageColumnName(language);
    if (!columnName) {
      return responseError(res, 400, 'Неподдерживаемый язык');
    }
    const tableName = `${language}_words`;
    const query = `
      INSERT INTO ${tableName} (word_ru, ${columnName}, category_id)
      VALUES ($1, $2, $3)
      RETURNING word_id, word_ru, ${columnName} AS word_foreign, category_id
    `;
    const result = await pool.query(query, [word_ru, word_foreign, category_id]);
    res.json({ success: true, word: result.rows[0] });
  } catch (error) {
    console.error(error);
    responseError(res, 500, 'Ошибка при добавлении слова');
  }
});

app.put('/api/admin/words/:language/:wordId', async (req, res) => {
  try {
    const { language, wordId } = req.params;
    const { word_ru, word_foreign, category_id } = req.body;
    if (!word_ru || !word_foreign || !category_id) {
      return responseError(res, 400, 'Все поля обязательны');
    }
    const languageName = getLanguageName(language);
    if (!languageName) {
      return responseError(res, 400, 'Неподдерживаемый язык');
    }
    const columnName = getLanguageColumnName(language);
    if (!columnName) {
      return responseError(res, 400, 'Неподдерживаемый язык');
    }
    const tableName = `${language}_words`;
    const query = `
      UPDATE ${tableName}
      SET word_ru = $1, ${columnName} = $2, category_id = $3
      WHERE word_id = $4
      RETURNING word_id, word_ru, ${columnName} AS word_foreign, category_id
    `;
    const result = await pool.query(query, [word_ru, word_foreign, category_id, wordId]);
    if (result.rowCount === 0) {
      return responseError(res, 404, 'Слово не найдено');
    }
    res.json({ success: true, word: result.rows[0] });
  } catch (error) {
    console.error(error);
    responseError(res, 500, 'Ошибка при обновлении слова');
  }
});

app.delete('/api/admin/words/:language/:wordId', async (req, res) => {
  try {
    const { language, wordId } = req.params;
    const languageName = getLanguageName(language);
    if (!languageName) {
      return responseError(res, 400, 'Неподдерживаемый язык');
    }
    
    const tableName = `${language}_words`;
    const getWordQuery = `SELECT category_id FROM ${tableName} WHERE word_id = $1`;
    const wordResult = await pool.query(getWordQuery, [wordId]);
    
    if (wordResult.rowCount === 0) {
      return responseError(res, 404, 'Слово не найдено');
    }
    
    const categoryId = wordResult.rows[0].category_id;
    
    const languageQuery = await pool.query('SELECT language_id FROM languages WHERE name = $1', [languageName]);
    if (languageQuery.rowCount === 0) {
      return responseError(res, 400, 'Язык не найден');
    }
    const languageId = languageQuery.rows[0].language_id;
    
    const deleteQuery = `DELETE FROM ${tableName} WHERE word_id = $1`;
    await pool.query(deleteQuery, [wordId]);
    
    const countQuery = `SELECT COUNT(*) as count FROM ${tableName} WHERE category_id = $1`;
    const countResult = await pool.query(countQuery, [categoryId]);
    const newMaxWords = parseInt(countResult.rows[0].count);
    
    if (newMaxWords > 0) {
      const updateStatsQuery = `
        UPDATE stats 
        SET score = $1 
        WHERE category_id = $2 AND language_id = $3 AND score > $1
      `;
      await pool.query(updateStatsQuery, [newMaxWords, categoryId, languageId]);
    } else {
      const deleteStatsQuery = `
        DELETE FROM stats 
        WHERE category_id = $1 AND language_id = $2
      `;
      await pool.query(deleteStatsQuery, [categoryId, languageId]);
    }
    
    res.json({ success: true });
  } catch (error) {
    console.error(error);
    responseError(res, 500, 'Ошибка при удалении слова');
  }
});

app.get('/api/admin/users', async (req, res) => {
  try {
    const query = `
      SELECT u.user_id, u.login, u.registered_at, ut.name AS user_type
      FROM users u
      JOIN user_types ut ON ut.user_type_id = u.user_type_id
      ORDER BY u.registered_at DESC
    `;
    const result = await pool.query(query);
    res.json({ success: true, users: result.rows });
  } catch (error) {
    console.error(error);
    responseError(res, 500, 'Ошибка при получении пользователей');
  }
});

app.post('/api/admin/users', async (req, res) => {
  try {
    const { login, password } = req.body;
    if (!login || !password) {
      return responseError(res, 400, 'Логин и пароль обязательны');
    }
    const existing = await fetchUserByLogin(login);
    if (existing) {
      return responseError(res, 409, 'Пользователь с таким логином уже существует');
    }
    const clientUserTypeName = getClientUserTypeName();
    const userTypeId = await ensureUserType(clientUserTypeName);
    const passwordHash = await bcrypt.hash(password, BCRYPT_ROUNDS);
    const insertQuery = `
      INSERT INTO users (login, password_hash, user_type_id)
      VALUES ($1, $2, $3)
      RETURNING user_id, login, registered_at
    `;
    const result = await pool.query(insertQuery, [login, passwordHash, userTypeId]);
    const userTypeQuery = await pool.query('SELECT name FROM user_types WHERE user_type_id = $1', [userTypeId]);
    const userTypeName = userTypeQuery.rows[0]?.name || clientUserTypeName;
    res.status(201).json({
      success: true,
      user: {
        user_id: result.rows[0].user_id,
        login: result.rows[0].login,
        registered_at: result.rows[0].registered_at,
        user_type: userTypeName
      }
    });
  } catch (error) {
    console.error(error);
    responseError(res, 500, 'Ошибка при добавлении пользователя');
  }
});

app.put('/api/admin/users/:userId', async (req, res) => {
  try {
    const { userId } = req.params;
    const { login, password } = req.body;
    if (!login) {
      return responseError(res, 400, 'Логин обязателен');
    }
    
    const adminUserTypeName = await getAdminUserTypeName();
    if (!adminUserTypeName) {
      return responseError(res, 500, 'Тип администратора не найден');
    }
    
    const userQuery = `
      SELECT u.user_id, ut.name AS user_type
      FROM users u
      JOIN user_types ut ON ut.user_type_id = u.user_type_id
      WHERE u.user_id = $1
    `;
    const userResult = await pool.query(userQuery, [userId]);
    if (userResult.rowCount === 0) {
      return responseError(res, 404, 'Пользователь не найден');
    }
    if (userResult.rows[0].user_type === adminUserTypeName) {
      return responseError(res, 403, 'Нельзя редактировать администратора');
    }
    
    const existing = await fetchUserByLogin(login);
    if (existing && existing.user_id !== parseInt(userId)) {
      return responseError(res, 409, 'Пользователь с таким логином уже существует');
    }
    
    let updateQuery;
    let params;
    if (password) {
      const passwordHash = await bcrypt.hash(password, BCRYPT_ROUNDS);
      updateQuery = `
        UPDATE users
        SET login = $1, password_hash = $2
        WHERE user_id = $3
        RETURNING user_id, login, registered_at
      `;
      params = [login, passwordHash, userId];
    } else {
      updateQuery = `
        UPDATE users
        SET login = $1
        WHERE user_id = $2
        RETURNING user_id, login, registered_at
      `;
      params = [login, userId];
    }
    
    const result = await pool.query(updateQuery, params);
    if (result.rowCount === 0) {
      return responseError(res, 404, 'Пользователь не найден');
    }
    
    const updatedUserTypeQuery = await pool.query(
      'SELECT ut.name AS user_type FROM users u JOIN user_types ut ON ut.user_type_id = u.user_type_id WHERE u.user_id = $1',
      [userId]
    );
    const updatedUserTypeName = updatedUserTypeQuery.rows[0]?.user_type || '';
    
    res.json({
      success: true,
      user: {
        user_id: result.rows[0].user_id,
        login: result.rows[0].login,
        registered_at: result.rows[0].registered_at,
        user_type: updatedUserTypeName
      }
    });
  } catch (error) {
    console.error(error);
    responseError(res, 500, 'Ошибка при обновлении пользователя');
  }
});

app.delete('/api/admin/users/:userId', async (req, res) => {
  try {
    const { userId } = req.params;
    
    const adminUserTypeName = await getAdminUserTypeName();
    if (!adminUserTypeName) {
      return responseError(res, 500, 'Тип администратора не найден');
    }
    
    const userQuery = `
      SELECT u.user_id, ut.name AS user_type
      FROM users u
      JOIN user_types ut ON ut.user_type_id = u.user_type_id
      WHERE u.user_id = $1
    `;
    const userResult = await pool.query(userQuery, [userId]);
    if (userResult.rowCount === 0) {
      return responseError(res, 404, 'Пользователь не найден');
    }
    if (userResult.rows[0].user_type === adminUserTypeName) {
      return responseError(res, 403, 'Нельзя удалить администратора');
    }
    
    const deleteQuery = 'DELETE FROM users WHERE user_id = $1';
    const result = await pool.query(deleteQuery, [userId]);
    if (result.rowCount === 0) {
      return responseError(res, 404, 'Пользователь не найден');
    }
    
    res.json({ success: true });
  } catch (error) {
    console.error(error);
    responseError(res, 500, 'Ошибка при удалении пользователя');
  }
});

app.post('/api/admin/upload-image', upload.single('image'), async (req, res) => {
  try {
    if (!req.file) {
      return responseError(res, 400, 'Файл не загружен');
    }
    const imagePath = '/images/' + req.file.filename;
    res.json({
      success: true,
      imagePath: imagePath
    });
  } catch (error) {
    console.error(error);
    responseError(res, 500, 'Ошибка при загрузке изображения');
  }
});

app.get('/api/admin/categories', async (req, res) => {
  try {
    const result = await pool.query('SELECT category_id, name, image_path FROM card_categories ORDER BY category_id');
    res.json({ success: true, categories: result.rows });
  } catch (error) {
    console.error(error);
    responseError(res, 500, 'Ошибка при получении категорий');
  }
});

app.post('/api/admin/categories', async (req, res) => {
  try {
    const { name, image_path } = req.body;
    if (!name) {
      return responseError(res, 400, 'Название категории обязательно');
    }
    const existing = await pool.query('SELECT category_id FROM card_categories WHERE name = $1', [name]);
    if (existing.rowCount > 0) {
      return responseError(res, 409, 'Категория с таким названием уже существует');
    }
    const imagePath = (image_path && typeof image_path === 'string' && image_path.trim() !== '') ? image_path.trim() : '';
    const insertQuery = `
      INSERT INTO card_categories (name, image_path)
      VALUES ($1, $2)
      RETURNING category_id, name, image_path
    `;
    const result = await pool.query(insertQuery, [name, imagePath]);
    res.status(201).json({
      success: true,
      category: result.rows[0]
    });
  } catch (error) {
    console.error('Ошибка при добавлении категории:', error);
    responseError(res, 500, 'Ошибка при добавлении категории');
  }
});

app.put('/api/admin/categories/:categoryId', async (req, res) => {
  try {
    const { categoryId } = req.params;
    const { name, image_path } = req.body;
    if (!name) {
      return responseError(res, 400, 'Название категории обязательно');
    }
    const existing = await pool.query('SELECT category_id FROM card_categories WHERE name = $1 AND category_id != $2', [name, categoryId]);
    if (existing.rowCount > 0) {
      return responseError(res, 409, 'Категория с таким названием уже существует');
    }
    const categoryCheck = await pool.query('SELECT category_id, image_path FROM card_categories WHERE category_id = $1', [categoryId]);
    if (categoryCheck.rowCount === 0) {
      return responseError(res, 404, 'Категория не найдена');
    }
    const oldImagePath = categoryCheck.rows[0].image_path;
    const imagePath = (image_path !== undefined && image_path !== null && typeof image_path === 'string' && image_path.trim() !== '') ? image_path.trim() : '';
    
    if (oldImagePath && oldImagePath !== imagePath) {
      let oldFilePath = '';
      if (oldImagePath.startsWith('/images/')) {
        oldFilePath = path.join(uploadsDir, oldImagePath.replace('/images/', ''));
      } else if (oldImagePath.startsWith('assets/images/')) {
        oldFilePath = path.join(__dirname, 'mobile', oldImagePath);
      }
      
      if (oldFilePath && fs.existsSync(oldFilePath)) {
        try {
          fs.unlinkSync(oldFilePath);
        } catch (fileError) {
          console.error('Ошибка при удалении старого файла изображения:', fileError);
        }
      }
    }
    
    let updateQuery;
    let params;
    if (imagePath !== '') {
      updateQuery = `
        UPDATE card_categories
        SET name = $1, image_path = $2
        WHERE category_id = $3
        RETURNING category_id, name, image_path
      `;
      params = [name, imagePath, categoryId];
    } else {
      updateQuery = `
        UPDATE card_categories
        SET name = $1
        WHERE category_id = $2
        RETURNING category_id, name, image_path
      `;
      params = [name, categoryId];
    }
    const result = await pool.query(updateQuery, params);
    if (result.rowCount === 0) {
      return responseError(res, 404, 'Категория не найдена');
    }
    res.json({
      success: true,
      category: result.rows[0]
    });
  } catch (error) {
    console.error(error);
    responseError(res, 500, 'Ошибка при обновлении категории');
  }
});

app.delete('/api/admin/categories/:categoryId', async (req, res) => {
  try {
    const { categoryId } = req.params;
    const categoryCheck = await pool.query('SELECT category_id, image_path FROM card_categories WHERE category_id = $1', [categoryId]);
    if (categoryCheck.rowCount === 0) {
      return responseError(res, 404, 'Категория не найдена');
    }
    const wordsCheck = await pool.query(
      `SELECT COUNT(*) as count FROM (
        SELECT word_id FROM english_words WHERE category_id = $1
        UNION ALL
        SELECT word_id FROM spanish_words WHERE category_id = $1
        UNION ALL
        SELECT word_id FROM french_words WHERE category_id = $1
      ) as all_words`,
      [categoryId]
    );
    const wordsCount = parseInt(wordsCheck.rows[0].count);
    if (wordsCount > 0) {
      return responseError(res, 400, 'Нельзя удалить категорию, в которой есть слова');
    }
    const imagePath = categoryCheck.rows[0].image_path;
    if (imagePath) {
      let filePath = '';
      if (imagePath.startsWith('/images/')) {
        filePath = path.join(uploadsDir, imagePath.replace('/images/', ''));
      } else if (imagePath.startsWith('assets/images/')) {
        filePath = path.join(__dirname, 'mobile', imagePath);
      }
      
      if (filePath && fs.existsSync(filePath)) {
        try {
          fs.unlinkSync(filePath);
        } catch (fileError) {
          console.error('Ошибка при удалении файла изображения:', fileError);
        }
      }
    }
    const deleteQuery = 'DELETE FROM card_categories WHERE category_id = $1';
    const result = await pool.query(deleteQuery, [categoryId]);
    if (result.rowCount === 0) {
      return responseError(res, 404, 'Категория не найдена');
    }
    res.json({ success: true });
  } catch (error) {
    console.error(error);
    responseError(res, 500, 'Ошибка при удалении категории');
  }
});

app.listen(PORT, () => {
  console.log(`Запущен http://localhost:${PORT}`);
});

