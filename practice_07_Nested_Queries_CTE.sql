-- ===============================
-- ПРАКТИЧНА РОБОТА 7
-- Тема: «Вкладені запити. Повторне використання коду»
-- ===============================
-- Мета: Навчитись використовувати вкладені запити (subqueries) 
--       і загальні табличні вирази (CTE) для повторного використання результатів,
--       аналітики та оптимізації складних вибірок
-- ===============================

USE publishing;


-- ===============================
-- ЗАДАЧА 1: Підзапит для авторів без продажів
-- ===============================
-- Повертає авторів, для яких жодна книга не має замовлень

SELECT a.AuthorID, a.Name
FROM Authors a
WHERE NOT EXISTS (
  SELECT 1
  FROM AuthorBook ab
  JOIN OrderItem oi ON oi.BookID = ab.BookID
  WHERE ab.AuthorID = a.AuthorID
);


-- ===============================
-- ЗАДАЧА 2: Альтернативний спосіб - з використанням IN
-- ===============================

SELECT a.AuthorID, a.Name
FROM Authors a
WHERE a.AuthorID NOT IN (
  SELECT DISTINCT ab.AuthorID
  FROM AuthorBook ab
  WHERE ab.BookID IN (
    SELECT oi.BookID FROM OrderItem oi
  )
);


-- ===============================
-- ЗАДАЧА 3: Книги з продажами вище середнього
-- ===============================
-- Порівняти продажі кожної книги із середнім рівнем по всіх замовленнях

SELECT b.Title, SUM(oi.Quantity * oi.UnitPrice) AS Revenue
FROM OrderItem oi
JOIN Books b ON b.BookID = oi.BookID
GROUP BY b.Title
HAVING Revenue > (
  SELECT AVG(Quantity * UnitPrice) FROM OrderItem
);


-- ===============================
-- ЗАДАЧА 4: CTE - Рейтинг книг у межах жанру
-- ===============================
-- Показати найприбутковіші книги в кожному жанрі

WITH sales AS (
  SELECT b.BookID, b.Title, b.Genre, SUM(oi.Quantity * oi.UnitPrice) AS Revenue
  FROM Books b
  JOIN OrderItem oi ON oi.BookID = b.BookID
  GROUP BY b.BookID, b.Title, b.Genre
)
SELECT Title, Genre, Revenue,
       RANK() OVER (PARTITION BY Genre ORDER BY Revenue DESC) AS GenreRank
FROM sales;


-- ===============================
-- ЗАДАЧА 5: CTE - Детальна аналітика продажів
-- ===============================

WITH book_sales AS (
  SELECT 
    b.BookID,
    b.Title,
    b.Genre,
    COUNT(DISTINCT oi.OrderID) AS OrderCount,
    SUM(oi.Quantity) AS TotalQty,
    SUM(oi.Quantity * oi.UnitPrice) AS TotalRevenue,
    ROUND(AVG(oi.UnitPrice), 2) AS AvgPrice
  FROM Books b
  LEFT JOIN OrderItem oi ON b.BookID = oi.BookID
  GROUP BY b.BookID, b.Title, b.Genre
)
SELECT *
FROM book_sales
ORDER BY TotalRevenue DESC;


-- ===============================
-- ЗАДАЧА 6: CTE - Мультирівневий запит
-- ===============================

WITH book_sales AS (
  SELECT b.BookID, b.Title, b.Genre, 
         SUM(oi.Quantity * oi.UnitPrice) AS Revenue
  FROM Books b
  JOIN OrderItem oi ON b.BookID = oi.BookID
  GROUP BY b.BookID, b.Title, b.Genre
),
genre_avg AS (
  SELECT Genre, AVG(Revenue) AS AvgGenreRevenue
  FROM book_sales
  GROUP BY Genre
)
SELECT bs.Title, bs.Genre, bs.Revenue, ga.AvgGenreRevenue,
       ROUND(bs.Revenue - ga.AvgGenreRevenue, 2) AS DifferenceFromAvg
FROM book_sales bs
JOIN genre_avg ga ON bs.Genre = ga.Genre
ORDER BY bs.Genre, bs.Revenue DESC;


-- ===============================
-- ЗАДАЧА 7: VIEW - Повторне використання коду
-- ===============================
-- Створити подання для збереження часто використовуваного аналітичного запиту

CREATE OR REPLACE VIEW v_book_sales AS
SELECT b.BookID, b.Title, b.Genre,
       COUNT(DISTINCT oi.OrderID) AS OrderCount,
       SUM(oi.Quantity) AS TotalQty,
       SUM(oi.Quantity * oi.UnitPrice) AS Revenue
FROM Books b
LEFT JOIN OrderItem oi ON oi.BookID = b.BookID
GROUP BY b.BookID, b.Title, b.Genre;


-- Використання VIEW
SELECT * FROM v_book_sales ORDER BY Revenue DESC;


-- ===============================
-- ЗАДАЧА 8: VIEW для авторів та їх статистики
-- ===============================

CREATE OR REPLACE VIEW v_author_stats AS
SELECT 
  a.AuthorID,
  a.Name,
  a.Country,
  COUNT(DISTINCT b.BookID) AS TotalBooks,
  COUNT(DISTINCT oi.OrderID) AS TotalOrders,
  SUM(oi.Quantity) AS TotalQtySold,
  SUM(oi.Quantity * oi.UnitPrice) AS TotalRevenue
FROM Authors a
LEFT JOIN AuthorBook ab ON a.AuthorID = ab.AuthorID
LEFT JOIN Books b ON ab.BookID = b.BookID
LEFT JOIN OrderItem oi ON b.BookID = oi.BookID
GROUP BY a.AuthorID, a.Name, a.Country;


-- Використання VIEW
SELECT * FROM v_author_stats WHERE TotalRevenue > 0 ORDER BY TotalRevenue DESC;


-- ===============================
-- ЗАДАЧА 9: CTE з підсумковими даними
-- ===============================

WITH order_summary AS (
  SELECT 
    o.OrderID,
    o.OrderDate,
    o.ClientName,
    COUNT(oi.OrderItemID) AS ItemCount,
    SUM(oi.Quantity) AS TotalQty,
    SUM(oi.Quantity * oi.UnitPrice) AS OrderTotal
  FROM Orders o
  JOIN OrderItem oi ON o.OrderID = oi.OrderID
  GROUP BY o.OrderID, o.OrderDate, o.ClientName
)
SELECT *,
       CASE 
         WHEN OrderTotal > 500 THEN 'Large Order'
         WHEN OrderTotal > 200 THEN 'Medium Order'
         ELSE 'Small Order'
       END AS OrderCategory
FROM order_summary
ORDER BY OrderDate DESC;


-- ===============================
-- ЗАДАЧА 10: Вкладений запит для знаходження популярних клієнтів
-- ===============================

SELECT ClientName, COUNT(*) AS OrderCount, SUM(oi.Quantity * oi.UnitPrice) AS TotalSpent
FROM Orders o
JOIN OrderItem oi ON o.OrderID = oi.OrderID
WHERE o.OrderID IN (
  SELECT o2.OrderID
  FROM Orders o2
  WHERE o2.OrderDate >= DATE_SUB(CURDATE(), INTERVAL 6 MONTH)
)
GROUP BY o.ClientName
HAVING TotalSpent > 100
ORDER BY TotalSpent DESC;


-- ===============================
-- ЗАДАЧА 11: CTE - Часові ряди продажів
-- ===============================

WITH daily_sales AS (
  SELECT 
    o.OrderDate,
    COUNT(DISTINCT o.OrderID) AS OrdersPerDay,
    SUM(oi.Quantity) AS QtyPerDay,
    SUM(oi.Quantity * oi.UnitPrice) AS RevenuePerDay
  FROM Orders o
  JOIN OrderItem oi ON o.OrderID = oi.OrderID
  GROUP BY o.OrderDate
)
SELECT *,
       SUM(RevenuePerDay) OVER (ORDER BY OrderDate) AS CumulativeRevenue
FROM daily_sales
ORDER BY OrderDate;


-- ===============================
-- ЗАДАЧА 12: Рекурсивна CTE (Приклад структури)
-- ===============================
-- Генерування послідовності чисел від 1 до 10 (як приклад)

WITH RECURSIVE numbers AS (
  SELECT 1 AS num
  UNION ALL
  SELECT num + 1
  FROM numbers
  WHERE num < 10
)
SELECT num FROM numbers;


-- ===============================
-- ЗАДАЧА 13: Підзапит у SELECT
-- ===============================

SELECT 
  b.Title,
  b.Genre,
  (SELECT COUNT(*) FROM AuthorBook WHERE BookID = b.BookID) AS AuthorCount,
  (SELECT SUM(Quantity * UnitPrice) FROM OrderItem WHERE BookID = b.BookID) AS Revenue
FROM Books b
ORDER BY Revenue DESC;


-- ===============================
-- ЗАДАЧА 14: Попарне порівняння с CTE
-- ===============================

WITH book_stats AS (
  SELECT 
    b.BookID,
    b.Title,
    b.Genre,
    SUM(oi.Quantity * oi.UnitPrice) AS Revenue
  FROM Books b
  LEFT JOIN OrderItem oi ON b.BookID = oi.BookID
  GROUP BY b.BookID, b.Title, b.Genre
),
max_revenue AS (
  SELECT MAX(Revenue) AS MaxRevenue FROM book_stats
),
avg_revenue AS (
  SELECT AVG(Revenue) AS AvgRevenue FROM book_stats
)
SELECT 
  bs.Title,
  bs.Genre,
  bs.Revenue,
  mr.MaxRevenue,
  ar.AvgRevenue,
  ROUND(100.0 * bs.Revenue / mr.MaxRevenue, 2) AS PercentOfMax
FROM book_stats bs
CROSS JOIN max_revenue mr
CROSS JOIN avg_revenue ar
ORDER BY bs.Revenue DESC;


-- ===============================
-- ЗАДАЧА 15: VIEW з умовою
-- ===============================

CREATE OR REPLACE VIEW v_bestsellers AS
SELECT b.BookID, b.Title, b.Genre, b.ISBN,
       SUM(oi.Quantity) AS TotalQty,
       SUM(oi.Quantity * oi.UnitPrice) AS Revenue
FROM Books b
JOIN OrderItem oi ON b.BookID = oi.BookID
GROUP BY b.BookID, b.Title, b.Genre, b.ISBN
HAVING Revenue > 500;


SELECT * FROM v_bestsellers ORDER BY Revenue DESC;


-- ===============================
-- ЗАДАЧА 16: Комплексна CTE для звіту
-- ===============================

WITH monthly_data AS (
  SELECT 
    DATE_TRUNC(o.OrderDate, MONTH) AS Month,
    o.ClientName,
    COUNT(DISTINCT o.OrderID) AS Orders,
    SUM(oi.Quantity) AS Items,
    SUM(oi.Quantity * oi.UnitPrice) AS Revenue
  FROM Orders o
  JOIN OrderItem oi ON o.OrderID = oi.OrderID
  GROUP BY DATE_TRUNC(o.OrderDate, MONTH), o.ClientName
),
client_summary AS (
  SELECT 
    ClientName,
    COUNT(*) AS MonthsActive,
    SUM(Orders) AS TotalOrders,
    SUM(Revenue) AS TotalRevenue,
    ROUND(AVG(Revenue), 2) AS AvgMonthlyRevenue
  FROM monthly_data
  GROUP BY ClientName
)
SELECT *
FROM client_summary
WHERE TotalRevenue > 100
ORDER BY TotalRevenue DESC;
