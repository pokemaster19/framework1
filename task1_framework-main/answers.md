Теперь можно разобрать проект **по каждому файлу**, как это обычно спрашивают на защите.

# Общая архитектура

Проект состоит из 4 слоёв:

```text
Program.cs
    ↓
Middlewares
    ↓
Services
    ↓
Domain
```

## Логика работы

Когда приходит запрос:

```text
GET /api/books
```

он проходит такой путь:

```text
Клиент
 ↓
RequestIdMiddleware
 ↓
ErrorHandlingMiddleware
 ↓
TimingAndLogMiddleware
 ↓
Endpoint из Program.cs
 ↓
IBookRepository
 ↓
InMemoryBookRepository
 ↓
Ответ клиенту
```

---

# Program.cs

Самый главный файл.

Здесь происходит:

* настройка приложения;
* регистрация сервисов;
* подключение middleware;
* создание API endpoint'ов.

---

## Регистрация Swagger

```csharp
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();
```

Для автоматической документации API.

Поэтому открывается:

```text
http://localhost:54255
```

и отображается Swagger UI.

---

## Регистрация репозитория

```csharp
builder.Services.AddSingleton<
    IBookRepository,
    InMemoryBookRepository>();
```

Что это значит?

ASP.NET Core создаёт один экземпляр репозитория на всё приложение.

Пока сервер работает:

```text
книги сохраняются
```

После перезапуска:

```text
книги исчезают
```

потому что БД нет.

---

## Подключение middleware

```csharp
app.UseMiddleware<RequestIdMiddleware>();
app.UseMiddleware<ErrorHandlingMiddleware>();
app.UseMiddleware<TimingAndLogMiddleware>();
```

Порядок важен.

---

# Domain

Это предметная область.

Здесь лежат модели данных.

---

# Book.cs

```csharp
public sealed record Book(
    Guid Id,
    string Title,
    string Author,
    int Pages
);
```

Описывает книгу.

Поля:

```text
Id      - идентификатор
Title   - название
Author  - автор
Pages   - страницы
```

---

# CreateBookRequest.cs

```csharp
public sealed record CreateBookRequest(
    string Title,
    string Author,
    int Pages
);
```

Модель входного запроса.

Когда клиент отправляет:

```json
{
  "title": "Война и мир",
  "author": "Толстой",
  "pages": 1200
}
```

ASP.NET автоматически создаёт объект:

```csharp
CreateBookRequest
```

---

# ErrorResponse.cs

```csharp
public sealed record ErrorResponse(
    string Code,
    string Message,
    string RequestId
);
```

Единый формат ошибок.

Например:

```json
{
  "code": "validation",
  "message": "Название пустое",
  "requestId": "abc123"
}
```

Это требование задания.

---

# Errors

Папка для исключений.

---

# DomainException.cs

Базовый класс ошибок.

```csharp
public abstract class DomainException
```

Содержит:

```csharp
Code
StatusCode
Message
```

Например:

```text
validation
400
Название пустое
```

---

# ValidationException.cs

Ошибка валидации.

```csharp
throw new ValidationException(...)
```

Возвращает:

```text
400 Bad Request
```

---

# NotFoundException.cs

Ошибка поиска объекта.

```csharp
throw new NotFoundException(...)
```

Возвращает:

```text
404 Not Found
```

---

# Services

Слой бизнес-логики и хранения данных.

---

# IBookRepository.cs

Интерфейс репозитория.

```csharp
GetAll()
GetById()
Create()
```

Это контракт.

Любое хранилище обязано реализовать эти методы.

---

### Зачем интерфейс?

Чтобы потом легко заменить:

```text
InMemoryRepository
```

на

```text
SQL Repository
Mongo Repository
```

без изменения API.

Это частый вопрос преподавателей.

---

# InMemoryBookRepository.cs

Главное хранилище данных.

---

## Коллекция

```csharp
ConcurrentDictionary<Guid, Book>
```

Здесь хранятся книги.

Пример:

```text
GUID → Book
```

---

## GetAll()

Возвращает все книги.

```csharp
GetAll()
```

И сортирует их по названию.

---

## GetById()

Ищет книгу по GUID.

```csharp
GetById(Guid id)
```

Если нет:

```csharp
return null;
```

---

## Create()

Создаёт книгу.

Алгоритм:

```text
1 Проверить дубликаты
2 Сгенерировать GUID
3 Создать объект
4 Сохранить
5 Вернуть книгу
```

---

## Защита от дублей

Проверяется:

```csharp
Title
Author
```

Если совпадают:

```csharp
throw new ValidationException(...)
```

---

## Зачем нужен lock

```csharp
lock (_lock)
```

Это защита от одновременного создания одинаковых книг.

Если придут два запроса одновременно:

```text
POST /api/books
POST /api/books
```

не возникнет гонка данных.

Это как раз дополнительное требование из задания повышенного уровня.

---

# RequestId.cs

Очень любят спрашивать про этот файл.

---

## Назначение

Создаёт идентификатор запроса.

Например:

```text
5c6d3f4b7a6f4f5e
```

---

## Зачем это нужно

Чтобы связать:

```text
ошибку
лог
ответ клиенту
```

одним идентификатором.

---

## Что делает

Проверяет:

```http
X-Request-Id
```

Если клиент прислал свой ID:

```http
X-Request-Id: my-request
```

используется он.

Если нет:

```csharp
Guid.NewGuid()
```

создаётся новый.

---

# Middlewares

Самая важная часть лабораторной.

---

# RequestIdMiddleware

Первый middleware.

```csharp
RequestId.GetOrCreate(context);
```

Гарантирует наличие RequestId.

---

# ErrorHandlingMiddleware

Централизованная обработка ошибок.

---

### Что делает

Перехватывает:

```csharp
DomainException
```

и превращает её в JSON.

---

Например:

```csharp
throw new NotFoundException(...)
```

становится:

```json
{
  "code":"not_found",
  "message":"Книга не найдена",
  "requestId":"..."
}
```

---

### Почему это хорошо

Без него пришлось бы писать:

```csharp
try
{
}
catch
{
}
```

в каждом endpoint.

---

# TimingAndLogMiddleware

Замеряет время выполнения.

---

Использует:

```csharp
Stopwatch
```

---

Логирует:

```text
requestId
method
path
status
timeMs
```

Например:

```text
requestId=123
method=GET
path=/api/books
status=200
timeMs=3
```

---

# Endpoint'ы

## GET /api/books

Получить список книг.

---

### Поддерживает фильтрацию

По автору:

```text
?author=Толстой
```

---

По количеству страниц:

```text
?minPages=200
```

```text
?maxPages=500
```

---

### Поддерживает сортировку

```text
?sortBy=title
```

```text
?sortBy=author
```

```text
?sortBy=pages
```

Это дополнительная часть задания.

---

# GET /api/books/{id}

Получить книгу.

Если книги нет:

```csharp
throw new NotFoundException(...)
```

---

# POST /api/books

Создание книги.

---

Проверяется:

### Название

```csharp
Title не пустое
```

---

### Автор

```csharp
Author не пустой
```

---

### Страницы

```csharp
Pages > 0
```

---

### Ограничения длины

```csharp
Title <= 200
Author <= 100
```

---

После создания возвращается:

```http
201 Created
```

и заголовок:

```http
Location: /api/books/{id}
```

---

# Самые вероятные вопросы преподавателя

### Почему выбрали Minimal API?

Потому что для небольшой веб-службы не требуется создавать контроллеры. Код получается компактнее и проще для демонстрации конвейера обработки запросов.

---

### Почему используется Middleware?

Чтобы вынести общую функциональность (логирование, обработку ошибок, RequestId) из бизнес-логики и применять её ко всем запросам.

---

### Почему используется интерфейс IBookRepository?

Чтобы приложение зависело от абстракции, а не от конкретной реализации. Это позволяет заменить хранилище без изменения остального кода.

---

### Почему используется ConcurrentDictionary?

Потому что приложение может обрабатывать несколько запросов одновременно, и обычный Dictionary не гарантирует безопасную работу в многопоточной среде.

---

### Почему используется lock?

Чтобы два одновременных запроса не смогли создать одинаковые книги и нарушить целостность данных.

---

### Что является ядром каркаса?

Ядро каркаса — это middleware-конвейер (`RequestIdMiddleware`, `ErrorHandlingMiddleware`, `TimingAndLogMiddleware`) и механизм маршрутизации ASP.NET Core.

---

### Что относится к приложению?

Модель `Book`, репозиторий книг и правила валидации относятся к предметной области приложения и могут быть заменены на любую другую сущность (товары, студенты, заказы и т.д.).
