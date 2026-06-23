-- ===============================
-- ПРАКТИЧНА РОБОТА 5
-- Тема: «DQL команди (Data Query Language)»
-- ===============================
-- Мета: Закріпити практичні навички формування запитів для отримання даних 
--       використовуючи SELECT, WHERE, ORDER BY, GROUP BY, HAVING, JOIN, 
--       EXISTS, підзапити та віконні функції
-- ===============================

USE publishing;


-- ===============================
-- ЗАДАЧА 1: Прості вибірки
-- ===============================

-- Вибірка всіх авторів
SELECT * FROM authors;

-- Вибірка імен та країн авторів з України
SELECT Name, Country FROM authors WHERE Country = 'Ukraine';

-- Вибірка книг відсортованих за роком видання (від новіших до старіших)
SELECT Title, Genre, PublishYear FROM books ORDER BY PublishYear DESC;


-- ===============================
-- ЗАДАЧА 2: Зв'язки між таблицями (JOIN)
-- ===============================

-- Автори та їхні книги
SELECT a.Name AS Author, b.Title AS Book
FROM authors a
JOIN authorbook ab ON a.AuthorID = ab.AuthorID
JOIN books b ON b.BookID = ab.BookID;


-- ===============================
-- ЗАДАЧА 3: Фільтрація і сортування
-- ===============================

-- Книги певного жанру, від новіших до старіших
SELECT Title, Genre, PublishYear
FROM books
WHERE Genre = 'Technology'
ORDER BY PublishYear DESC;

-- Автори з конкретної країни
SELECT Name, Email
FROM authors
WHERE Country = 'Ukraine'
ORDER BY Name;


-- ===============================
-- ЗАДАЧА 4: Агрегація і групування
-- ===============================

-- Кількість книг за жанрами
SELECT b.Genre, COUNT(*) AS BooksCount
FROM books b
GROUP BY b.Genre
ORDER BY BooksCount DESC;

-- Топ-автори за кількістю книжок
SELECT a.AuthorID, a.Name, COUNT(*) AS BooksCount
FROM authorbook ab
JOIN authors a ON a.AuthorID = ab.AuthorID
GROUP BY a.AuthorID, a.Name
ORDER BY BooksCount DESC, a.Name;


-- ===============================
-- ЗАДАЧА 5: Використання HAVING (фільтр по агрегату)
-- ===============================

-- Книги з виручкою понад 300 швейцарських франків
SELECT b.Title, SUM(oi.Quantity * oi.UnitPrice) AS Revenue
FROM orderitem oi
JOIN books b ON b.BookID = oi.BookID
GROUP BY b.Title
HAVING Revenue > 300
ORDER BY Revenue DESC;

-- Продажі за книжками (кількість і сума)
SELECT b.BookID, b.Title,
       SUM(oi.Quantity)                         AS QtySold,
       SUM(oi.Quantity * oi.UnitPrice)          AS Revenue
FROM orderitem oi
JOIN books b ON b.BookID = oi.BookID
GROUP BY b.BookID, b.Title
ORDER BY Revenue DESC;


-- ===============================
-- ЗАДАЧА 6: Вкладені запити (Subqueries)
-- ===============================

-- Книги, які були замовлені (перевірка присутності в замовленнях)
SELECT b.Title
FROM books b
WHERE b.BookID IN (
    SELECT BookID
    FROM orderitem
);


-- ===============================
-- ЗАДАЧА 7: Використання EXISTS
-- ===============================

-- Автори, чиї книги були замовлені
SELECT a.Name
FROM authors a
WHERE EXISTS (
    SELECT 1
    FROM authorbook ab
    JOIN orderitem oi ON oi.BookID = ab.BookID
    WHERE ab.AuthorID = a.AuthorID
);

-- Автори, чиї книги НЕ були замовлені
SELECT a.AuthorID, a.Name
FROM authors a
WHERE NOT EXISTS (
  SELECT 1
  FROM authorbook ab
  JOIN orderitem oi ON oi.BookID = ab.BookID
  WHERE ab.AuthorID = a.AuthorID
);


-- ===============================
-- ЗАДАЧА 8: Аналітичні (віконні) функції
-- ===============================

-- Ранжування книжок за виручкою (в межах жанру)
WITH sales AS (
    SELECT b.BookID, b.Title, b.Genre,
           SUM(oi.Quantity * oi.UnitPrice) AS Revenue
    FROM orderitem oi
    JOIN books b ON b.BookID = oi.BookID
    GROUP BY b.BookID, b.Title, b.Genre
)
SELECT *,
       DENSE_RANK() OVER (PARTITION BY Genre ORDER BY Revenue DESC) AS GenreRank
FROM sales
ORDER BY Genre, GenreRank;

-- Рейтинг книг за виручкою
WITH sales AS (
    SELECT b.Title, b.Genre,
           SUM(oi.Quantity * oi.UnitPrice) AS Revenue
    FROM orderitem oi
    JOIN books b ON b.BookID = oi.BookID
    GROUP BY b.Title, b.Genre
)
SELECT *,
       RANK() OVER (PARTITION BY Genre ORDER BY Revenue DESC) AS GenreRank
FROM sales;


-- ===============================
-- ЗАДАЧА 9: Базові вибірки (читання таблиць для перевірки)
-- ===============================

-- Всі співробітники
SELECT EmployeeID, Name, Role, Email
FROM employees;

-- Всі автори
SELECT AuthorID, Name, Email, Country
FROM authors;

-- Всі книги
SELECT BookID, Title, Genre, ISBN, PublishYear
FROM books;


-- ===============================
-- ЗАДАЧА 10: Фільтрація й сортування (типові запити)
-- ===============================

-- Книги певного жанру за роками
SELECT Title, Genre, PublishYear
FROM books
WHERE Genre = 'Technology'
ORDER BY PublishYear DESC;

-- Автори з конкретної країни в алфавітному порядку
SELECT Name, Email
FROM authors
WHERE Country = 'Ukraine'
ORDER BY Name;


-- ===============================
-- ЗАДАЧА 11: JOIN - Автори та книги
-- ===============================

-- Книги з першим автором (AuthorOrder = 1)
SELECT b.BookID, b.Title, a.AuthorID, a.Name AS Author
FROM authorbook ab
JOIN authors a ON a.AuthorID = ab.AuthorID
JOIN books   b ON b.BookID   = ab.BookID
WHERE ab.AuthorOrder = 1
ORDER BY b.Title;


-- ===============================
-- ЗАДАЧА 12: JOIN - Співробітники та книги
-- ===============================

-- Хто і що робив по книгах (яку роль виконував)
SELECT e.Name  AS Employee,
       b.Title AS Book,
       eb.Task
FROM employeebook eb
JOIN employees e ON e.EmployeeID = eb.EmployeeID
JOIN books     b ON b.BookID     = eb.BookID
ORDER BY e.Name, b.Title;


-- ===============================
-- ЗАДАЧА 13: Замовлення з деталізацією
-- ===============================

-- Позиції замовлень з розрахунком суми
SELECT o.OrderID, o.OrderDate, o.ClientName,
       b.Title,
       oi.Quantity, oi.UnitPrice,
       (oi.Quantity * oi.UnitPrice) AS LineTotal
FROM orders o
JOIN orderitem oi ON oi.OrderID = o.OrderID
JOIN books b      ON b.BookID   = oi.BookID
ORDER BY o.OrderDate DESC, o.OrderID;

-- Підсумок по замовленню
SELECT o.OrderID, o.OrderDate, o.ClientName,
       SUM(oi.Quantity * oi.UnitPrice) AS OrderTotal
FROM orders o
JOIN orderitem oi ON oi.OrderID = o.OrderID
GROUP BY o.OrderID, o.OrderDate, o.ClientName
ORDER BY o.OrderDate DESC;


-- ===============================
-- ЗАДАЧА 14: Агрегації та рейтинги
-- ===============================

-- Топ-автори за кількістю книжок
SELECT a.AuthorID, a.Name, COUNT(*) AS BooksCount
FROM authorbook ab
JOIN authors a ON a.AuthorID = ab.AuthorID
GROUP BY a.AuthorID, a.Name
ORDER BY BooksCount DESC, a.Name;

-- Продажі за книжками (кількість і виручка)
SELECT b.BookID, b.Title,
       SUM(oi.Quantity)                         AS QtySold,
       SUM(oi.Quantity * oi.UnitPrice)          AS Revenue
FROM orderitem oi
JOIN books b ON b.BookID = oi.BookID
GROUP BY b.BookID, b.Title
ORDER BY Revenue DESC;


-- ===============================
-- ЗАДАЧА 15: HAVING - Фільтр по агрегату
-- ===============================

-- Книги з виручкою понад 300
SELECT b.Title,
       SUM(oi.Quantity * oi.UnitPrice) AS Revenue
FROM orderitem oi
JOIN books b ON b.BookID = oi.BookID
GROUP BY b.Title
HAVING Revenue > 300
ORDER BY Revenue DESC;


-- ===============================
-- ЗАДАЧА 16: Підзапити та EXISTS
-- ===============================

-- Автори, чиї книги не замовляли (аналітичний зріз)
SELECT a.AuthorID, a.Name
FROM authors a
WHERE NOT EXISTS (
  SELECT 1
  FROM authorbook ab
  JOIN orderitem oi ON oi.BookID = ab.BookID
  WHERE ab.AuthorID = a.AuthorID
);


-- ===============================
-- ЗАДАЧА 17: Дати, статуси, фільтри по періоду
-- ===============================

-- Замовлення за період + статус
SELECT OrderID, OrderDate, ClientName, Status
FROM orders
WHERE OrderDate BETWEEN DATE '2025-05-01' AND DATE '2025-05-31'
  AND Status IN ('New','Completed')
ORDER BY OrderDate DESC;


-- ===============================
-- ЗАДАЧА 18: Контроль зв'язків авторів та співробітників
-- ===============================

-- Інформація про контракти з доступом до даних контрагентів
SELECT 
    c.ContractID,
    a.Name      AS Author,
    e.Name      AS Employee,
    c.ContractType,
    c.StartDate,
    c.EndDate
FROM contracts c
LEFT JOIN authors   a ON a.AuthorID   = c.AuthorID
LEFT JOIN employees e ON e.EmployeeID = c.EmployeeID
ORDER BY c.StartDate DESC, c.ContractID;


-- ===============================
-- ЗАДАЧА 19: Вікна (MySQL 8+) - Ранжування
-- ===============================

-- Ранжування книжок за виручкою (в межах жанру)
WITH sales AS (
  SELECT b.BookID, b.Title, b.Genre,
         SUM(oi.Quantity * oi.UnitPrice) AS Revenue
  FROM orderitem oi
  JOIN books b ON b.BookID = oi.BookID
  GROUP BY b.BookID, b.Title, b.Genre
)
SELECT *,
       DENSE_RANK() OVER (PARTITION BY Genre ORDER BY Revenue DESC) AS GenreRank
FROM sales
ORDER BY Genre, GenreRank;
