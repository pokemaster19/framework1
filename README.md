# Мини веб-служба с конвейером обработки

Компактная веб-служба на Swift/Vapor для управления задачами с мощным конвейером обработки запросов.

## 🎯 Предметная область

Система управления задачами. Каждая задача включает:
- `id` — уникальный UUID
- `title` — название (обязательно)  
- `message` — описание (опционально)
- `date` — срок выполнения (опционально)

## 🚀 API

| Метод | Эндпоинт | Описание |
|-------|----------|----------|
| GET | `/api/items` | Список всех задач |
| GET | `/api/items/{id}` | Задача по ID |
| POST | `/api/items` | Создать задачу |

### Примеры запросов

```bash
# Список задач
curl http://localhost:8080/api/items

# Задача по ID
curl http://localhost:8080/api/items/<UUID>

# Создать задачу
curl -X POST http://localhost:8080/api/items \
  -H "Content-Type: application/json" \
  -d '{"title": "Новая задача", "message": "Описание", "date": "2026-03-01T12:00:00Z"}'

# Ошибка валидации (короткий title)
curl -X POST http://localhost:8080/api/items \
  -H "Content-Type: application/json" \
  -d '{"title": "AB"}'

# Несуществующая задача
curl http://localhost:8080/api/items/00000000-0000-0000-0000-000000000000
```

## ✅ Валидация

**Проверки при создании:**
1. **Title** — минимум 3 символа
2. **Date** — только будущие даты

## ❌ Единый формат ошибок

```json
{
  "code": "VALIDATION_FAILED", 
  "message": "title length must be more than 2",
  "requestId": "B84A3E2F-..."
}
```

**Поля:**
- `code` — NOT_FOUND, VALIDATION_FAILED, INTERNAL_ERROR
- `message` — человекочитаемое описание
- `requestId` — трекинг в логах

## 🔄 Конвейер обработки

```
Request → Timing → Logging → ErrorHandling → Handler → Response
```

### 1. **TimingMiddleware** ⏱️
Логирует время выполнения:
```
⏱️ completed in 1.2 ms
```

### 2. **LoggingMiddleware** 📝
- Генерирует `requestId`
- Добавляет в заголовок `X-Request-Id`
- Логирует запрос/ответ:
```
→ GET /api/items
← 200 OK
```

### 3. **ErrorHandlingMiddleware** 🛡️️
Перехватывает все ошибки:
- `Abort` → ErrorResponse
- `ValidationsError` → VALIDATION_FAILED
- `AppError` → кастомный код
- Неизвестные → INTERNAL_ERROR

## 🏗️ Архитектура

**Принципы:**
- **Одна ответственность** — каждый middleware делает одно дело
- **Независимость** — компоненты автономны
- **Расширяемость** — легко добавлять новые middleware

| **Ядро фреймворка** | **Приложение** |
|---------------------|----------------|
| Middleware API | Конкретные middleware |
| Routing | Роуты/контроллеры |
| Request storage | Модели данных |
| Error инфраструктура | Типы ошибок |

## 📊 Swagger UI
http://localhost:8080/swagger

## 🚀 Запуск

```bash
swift build
swift run
```

**Порт:** http://localhost:8080

## 📋 Требования & Зависимости

**Swift:** 6.0+

**Пакеты:**
- [Vapor](https://vapor.codes) 4.115.0
- [VaporToOpenAPI](https://github.com/dankinsoid/VaporToOpenAPI)

## ❓ Ответы на контрольные вопросы

### Независимые/Зависимые переменные
**Независимые:** входные данные, HTTP-метод, путь  
**Зависимые:** время ответа, статус, содержимое

### Угрозы валидности
- **Race conditions** → async/await
- **Воспроизводимость** → тестовые данные
- **Точность времени** → изолированное измерение

### Антипаттерны (избежаны)
- God Object → отдельные middleware
- Spaghetti → протокол репозитория
- Hardcoded strings → enum AppError

### Масштабирование ×10
- PostgreSQL/Redis вместо in-memory
- Connection pooling
- Rate limiting
- Кэширование + инвалидация
- Load balancer
