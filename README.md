# 🧠 Word Complexity API

**Rails 7.0.8.7 · Ruby 3.2.3 · SQLite · Sidekiq · RSpec**

---

## 📖 Описание

**Word Complexity API** — асинхронный API-сервис, который принимает список английских слов  
и рассчитывает для каждого **индекс сложности** (`complexity score`):

```
score = (synonyms + antonyms) / definitions
```

Сервис обращается к публичному словарю  
👉 https://api.dictionaryapi.dev/api/v2/entries/en/<word>  
и анализирует количество определений, синонимов и антонимов.

---

## ⚙️ Как это работает

### 1. Пользователь
Отправляет `POST /api/v1/complexity_scores` с массивом слов:
```json
["happy", "sad", "word"]
```
или
```json
{ "words": ["happy", "sad", "word"] }
```

### 2. Контроллер
`Api::V1::ComplexityScoresController`:
- Валидирует данные через `WordsForm`.
- Создаёт запись `JobResult(status: :pending)`.
- Запускает фоновую задачу `ComplexityScoreJob.perform_later(job.uid)`.
- Возвращает `202 Accepted` и `job_id`.

### 3. Фоновая задача
`ComplexityScoreJob`:
- Помечает `JobResult` как `in_progress`.
- Для каждого слова вызывает `DictionaryApiClient.fetch_counts(word)`.
- Считает метрики, вычисляет `ComplexityScoreCalculator.compute(**counts)`.
- При ошибке (404) добавляет `errors_map[word] = 'not_found'`.
- Обновляет `JobResult` (`status: :completed`, `result`, `errors_map`).

### 4. API на чтение
`GET /api/v1/complexity_scores/:job_id`:
- `pending` / `in_progress` — только статус.
- `completed` — результаты и ошибки.
- `failed` — `error_message`.
- `404` — `Job not found`.

---

## ⚙️ Стек технологий

- **Ruby:** 3.2.3  
- **Rails:** 7.0.8.7 (API)
- **База:** SQLite (демо), PostgreSQL (прод)
- **Очереди:** ActiveJob + Sidekiq (Redis)
- **HTTP-клиент:** Faraday
- **Тестирование:** RSpec, FactoryBot, WebMock

---

## 🚀 Установка и запуск

```bash
git clone <repo-url>
cd word_complexity_api

bundle install
rails db:create db:migrate
```

### Redis + Sidekiq
```bash
sudo service redis-server start

export REDIS_URL=redis://127.0.0.1:6379/0
bundle exec sidekiq -C config/sidekiq.yml
```

### Сервер
```bash
bundle exec rails s -p 3000
```

---

## 🧩 API эндпоинты

### POST `/api/v1/complexity_scores`

Создаёт задачу.

**Пример тела:**
```json
["happy", "joyful", "sad"]
```

**Ответ:**
```json
{ "job_id": "uuid" }
```

---

### GET `/api/v1/complexity_scores/:job_id`

**Примеры:**

⏳
```json
{ "status": "in_progress" }
```

✅
```json
{
  "status": "completed",
  "result": { "happy": 1.0 },
  "errors": { "zzz": "not_found" }
}
```

❌
```json
{ "status": "failed", "error_message": "..." }
```

---

## 🔢 Примеры через curl

```bash
curl -X POST http://localhost:3000/api/v1/complexity_scores   -H "Content-Type: application/json"   -d '["happy","word","zzz"]'
```

```bash
curl http://localhost:3000/api/v1/complexity_scores/<job_id>
```

---

## 🧱 Структура проекта

```
app/
 ├─ controllers/api/v1/complexity_scores_controller.rb
 ├─ forms/words_form.rb
 ├─ jobs/complexity_score_job.rb
 ├─ models/job_result.rb
 ├─ services/
 │   ├─ dictionary_api_client.rb
 │   └─ complexity_score_calculator.rb
spec/
 ├─ services/
 ├─ jobs/
 └─ requests/
```

---

## 🧪 Тесты

```bash
RUBYOPT='-rlogger' bundle exec rspec
```

---

## ⚡ Примечания

- SQLite хранит JSON как TEXT, для продакшена лучше PostgreSQL с `jsonb`.
- Асинхронность — через ActiveJob/Sidekiq.
- Sidekiq UI можно подключить через `mount Sidekiq::Web => '/sidekiq'`.

---