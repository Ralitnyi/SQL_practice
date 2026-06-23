-- ===============================
-- ПРАКТИЧНА РОБОТА 8
-- Тема: «Додаткові вбудовані SQL функції»
-- ===============================
-- Мета: Навчитися застосовувати вбудовані SQL-функції різних типів
--       (агрегатні, рядкові, числові, часові, логічні)
--       для аналізу та представлення даних
-- ===============================

USE publishing;


-- ===============================
-- ЗАДАЧА 1: Текстові (рядкові) функції
-- ===============================

-- 1.1: UPPER - Перетворення в верхній регістр
SELECT UPPER(Name) AS AuthorNameUpper
FROM Authors;

-- 1.2: LOWER - Перетворення в нижній регістр
SELECT LOWER(Name) AS AuthorNameLower, LOWER(Email) AS EmailLower
FROM Authors;

-- 1.3: CONCAT - Об'єднання рядків
SELECT CONCAT(Name, ' <', Email, '>') AS Signature
FROM Employees;

-- 1.4: CONCAT_WS - Об'єднання з роздільником
SELECT CONCAT_WS(', ', Name, Email, Phone) AS AuthorInfo
FROM Authors;

-- 1.5: LENGTH - Довжина рядка
SELECT Title, LENGTH(Title) AS TitleLength
FROM Books;

-- 1.6: SUBSTRING - Витяг частини рядка
-- Перші 10 символів назв книг
SELECT Title, SUBSTRING(Title, 1, 10) AS TitleShort
FROM Books;

-- 1.7: REPLACE - Заміна тексту
SELECT Title, REPLACE(Title, 'SQL', 'Database') AS ModifiedTitle
FROM Books;

-- 1.8: TRIM - Видалення пробілів
SELECT Name, TRIM(Name) AS TrimmedName
FROM Authors;

-- 1.9: LIKE - Пошук за шаблоном
SELECT Name, Email
FROM Employees
WHERE Email LIKE '%pub.ch%';

-- 1.10: INSTR - Знаходження позиції підрядка
SELECT Email, INSTR(Email, '@') AS AtSignPosition
FROM Authors
WHERE Email IS NOT NULL;


-- ===============================
-- ЗАДАЧА 2: Числові функції
-- ===============================

-- 2.1: ROUND - Округлення числа
SELECT OrderID, ROUND(SUM(Quantity * UnitPrice), 2) AS TotalRevenue
FROM OrderItem
GROUP BY OrderID;

-- 2.2: CEIL - Округлення вгору
SELECT 
  Title,
  CEIL(AVG(UnitPrice)) AS CeiledPrice
FROM Books b
LEFT JOIN OrderItem oi ON b.BookID = oi.BookID
GROUP BY b.BookID, Title;

-- 2.3: FLOOR - Округлення вниз
SELECT 
  BookID,
  FLOOR(AVG(UnitPrice)) AS FlooredPrice
FROM OrderItem
GROUP BY BookID;

-- 2.4: ABS - Абсолютне значення
SELECT 
  Price1 = 100,
  Price2 = -50,
  ABS(50 - 100) AS Difference;

-- 2.5: MOD - Залишок від ділення
SELECT OrderItemID, Quantity, MOD(Quantity, 2) AS IsOdd
FROM OrderItem;

-- 2.6: POWER - Піднесення до степеня
SELECT 
  BookID,
  Quantity,
  POWER(Quantity, 2) AS QuantitySquared
FROM OrderItem;

-- 2.7: SQRT - Квадратний корінь
SELECT 
  BookID,
  Quantity,
  SQRT(Quantity) AS SquareRoot
FROM OrderItem;

-- 2.8: AVG, MIN, MAX - Агрегатні функції
SELECT 
  ROUND(AVG(UnitPrice), 2) AS AvgPrice,
  MIN(UnitPrice) AS MinPrice,
  MAX(UnitPrice) AS MaxPrice
FROM OrderItem;

-- 2.9: SUM - Сума
SELECT SUM(Quantity * UnitPrice) AS TotalRevenue
FROM OrderItem;

-- 2.10: COUNT - Підрахунок
SELECT COUNT(*) AS TotalItems, COUNT(DISTINCT BookID) AS UniqueBooks
FROM OrderItem;


-- ===============================
-- ЗАДАЧА 3: Часові (дата/час) функції
-- ===============================

-- 3.1: CURDATE - Поточна дата
SELECT CURDATE() AS Today;

-- 3.2: CURTIME - Поточний час
SELECT CURTIME() AS CurrentTime;

-- 3.3: NOW - Поточна дата та час
SELECT NOW() AS NowDateTime;

-- 3.4: YEAR - Розбір року
SELECT ContractID, YEAR(StartDate) AS YearStart
FROM Contracts;

-- 3.5: MONTH - Розбір місяця
SELECT ContractID, MONTH(StartDate) AS MonthStart
FROM Contracts;

-- 3.6: DAY - Розбір дня
SELECT ContractID, DAY(StartDate) AS DayStart
FROM Contracts;

-- 3.7: DATEDIFF - Різниця між датами (в днях)
SELECT OrderID, OrderDate, DATEDIFF(CURDATE(), OrderDate) AS DaysAgo
FROM Orders
ORDER BY OrderDate DESC;

-- 3.8: DATE_ADD - Додавання днів/місяців/років
SELECT 
  OrderDate,
  DATE_ADD(OrderDate, INTERVAL 30 DAY) AS DeliveryDate,
  DATE_ADD(OrderDate, INTERVAL 3 MONTH) AS WarrantyExpires
FROM Orders;

-- 3.9: DATE_SUB - Віднімання днів/місяців
SELECT 
  OrderDate,
  DATE_SUB(OrderDate, INTERVAL 7 DAY) AS WeekBefore
FROM Orders;

-- 3.10: DATE_FORMAT - Форматування дати
SELECT 
  OrderDate,
  DATE_FORMAT(OrderDate, '%Y-%m-%d') AS FormattedDate,
  DATE_FORMAT(OrderDate, '%d.%m.%Y') AS EuropeanFormat,
  DATE_FORMAT(OrderDate, '%b %d, %Y') AS LongFormat
FROM Orders;

-- 3.11: LAST_DAY - Останній день місяця
SELECT 
  OrderDate,
  LAST_DAY(OrderDate) AS MonthEnd
FROM Orders;

-- 3.12: STR_TO_DATE - Парсинг рядка в дату
-- Приклад (потрібно мати рядок дати)
SELECT STR_TO_DATE('01-06-2025', '%d-%m-%Y') AS ParsedDate;

-- 3.13: Замовлення більше ніж 100 днів тому
SELECT OrderID, OrderDate, DATEDIFF(CURDATE(), OrderDate) AS DaysAgo
FROM Orders
WHERE DATEDIFF(CURDATE(), OrderDate) > 100;

-- 3.14: Контракти за рік вставки
SELECT ContractID, YEAR(StartDate) AS YearStart, MONTH(StartDate) AS MonthStart, DAY(StartDate) AS DayStart
FROM Contracts;


-- ===============================
-- ЗАДАЧА 4: Логічні та умовні функції
-- ===============================

-- 4.1: IF - Простий умовний оператор
SELECT 
  ContractID,
  IF(EndDate IS NULL, 'Active', 'Closed') AS ContractStatus
FROM Contracts;

-- 4.2: CASE - Складна умовна логіка
SELECT 
  Title, 
  PublishYear,
  CASE
    WHEN PublishYear >= 2025 THEN 'Нові видання'
    WHEN PublishYear BETWEEN 2020 AND 2024 THEN 'Сучасні'
    WHEN PublishYear BETWEEN 2015 AND 2019 THEN 'Недавні'
    ELSE 'Архів'
  END AS Category
FROM Books;

-- 4.3: CASE з JOINом
SELECT 
  o.OrderID,
  o.ClientName,
  CASE o.Status
    WHEN 'New' THEN 'Нове замовлення'
    WHEN 'InProgress' THEN 'На обробці'
    WHEN 'Completed' THEN 'Готово'
    WHEN 'Canceled' THEN 'Скасовано'
    ELSE 'Невідомо'
  END AS StatusDescription
FROM Orders o;

-- 4.4: Вкладена CASE
SELECT 
  Title,
  Genre,
  PublishYear,
  CASE
    WHEN Genre = 'Technology' THEN
      CASE
        WHEN PublishYear >= 2024 THEN 'Свіжа ІТ'
        ELSE 'Стара ІТ'
      END
    WHEN Genre = 'Fiction' THEN 'Художня'
    ELSE 'Інше'
  END AS CategoryDetails
FROM Books;

-- 4.5: Умовна агрегація
SELECT 
  Genre,
  COUNT(*) AS TotalBooks,
  COUNT(CASE WHEN PublishYear >= 2024 THEN 1 END) AS NewBooks,
  COUNT(CASE WHEN PublishYear < 2024 THEN 1 END) AS OldBooks
FROM Books
GROUP BY Genre;


-- ===============================
-- ЗАДАЧА 5: Службові функції (NULL handling)
-- ===============================

-- 5.1: IFNULL - Заміна NULL на значення
SELECT 
  Name, 
  IFNULL(Phone, '— не вказано —') AS PhoneDisplay
FROM Authors;

-- 5.2: COALESCE - Вибір першого не-NULL значення
SELECT 
  ContractID,
  COALESCE(
    (SELECT Name FROM Authors WHERE AuthorID = Contracts.AuthorID),
    (SELECT Name FROM Employees WHERE EmployeeID = Contracts.EmployeeID),
    'Unknown'
  ) AS PartyName
FROM Contracts;

-- 5.3: NULLIF - Порівняння та обнулення
SELECT 
  BookID,
  Quantity,
  NULLIF(Quantity, 0) AS QuantityOrNull
FROM OrderItem;

-- 5.4: Перевірка валідності email
SELECT 
  Name, 
  Email,
  CASE
    WHEN Email IS NULL THEN 'Немає email'
    WHEN Email LIKE '%@%' THEN 'Валідний email'
    ELSE 'Невалідний email'
  END AS EmailStatus
FROM Employees;


-- ===============================
-- ЗАДАЧА 6: Комбіновані функції - Звітність
-- ===============================

-- 6.1: Звіт по замовленнях з форматуванням
SELECT 
  CONCAT('Order #', OrderID) AS OrderNumber,
  CONCAT(DATE_FORMAT(OrderDate, '%d.%m.%Y'), ' о ', DATE_FORMAT(NOW(), '%H:%i')) AS FormattedDate,
  UPPER(ClientName) AS ClientName,
  CASE Status
    WHEN 'New' THEN 'Нове'
    WHEN 'InProgress' THEN 'Обробляється'
    WHEN 'Completed' THEN 'Готово'
    ELSE 'Скасовано'
  END AS StatusDesc
FROM Orders
ORDER BY OrderDate DESC;

-- 6.2: Форматований список авторів з контактами
SELECT 
  CONCAT(
    UPPER(SUBSTRING(Name, 1, 1)), 
    LOWER(SUBSTRING(Name, 2))
  ) AS FormattedName,
  IFNULL(Email, 'N/A') AS Email,
  IFNULL(Phone, 'N/A') AS Phone,
  UPPER(Country) AS Country
FROM Authors
ORDER BY Name;

-- 6.3: Детальна аналітика продажів
SELECT 
  b.Title,
  COUNT(DISTINCT oi.OrderID) AS OrdersCount,
  SUM(oi.Quantity) AS TotalQty,
  ROUND(SUM(oi.Quantity * oi.UnitPrice), 2) AS Revenue,
  ROUND(AVG(oi.UnitPrice), 2) AS AvgPrice,
  MIN(oi.UnitPrice) AS MinPrice,
  MAX(oi.UnitPrice) AS MaxPrice
FROM Books b
LEFT JOIN OrderItem oi ON b.BookID = oi.BookID
GROUP BY b.BookID, b.Title
HAVING Revenue > 0
ORDER BY Revenue DESC;

-- 6.4: Статистика по жанрам
SELECT 
  Genre,
  COUNT(*) AS BookCount,
  ROUND(AVG(YEAR(CURDATE()) - PublishYear), 1) AS AvgAge,
  COUNT(CASE WHEN YEAR(CURDATE()) - PublishYear <= 2 THEN 1 END) AS RecentBooks
FROM Books
GROUP BY Genre;

-- 6.5: Активність клієнтів
SELECT 
  ClientName,
  COUNT(DISTINCT OrderID) AS OrderCount,
  ROUND(SUM(oi.Quantity * oi.UnitPrice), 2) AS TotalSpent,
  MAX(o.OrderDate) AS LastOrderDate,
  DATEDIFF(CURDATE(), MAX(o.OrderDate)) AS DaysSinceLastOrder
FROM Orders o
LEFT JOIN OrderItem oi ON o.OrderID = oi.OrderID
GROUP BY ClientName
ORDER BY TotalSpent DESC;


-- ===============================
-- ЗАДАЧА 7: Статистичні функції
-- ===============================

-- 7.1: Розподіл замовлень по статусам
SELECT 
  Status,
  COUNT(*) AS Count,
  ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM Orders), 2) AS Percentage
FROM Orders
GROUP BY Status;

-- 7.2: Розподіл книг по жанрам
SELECT 
  Genre,
  COUNT(*) AS BookCount,
  ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM Books), 2) AS PercentageOfTotal
FROM Books
GROUP BY Genre
ORDER BY BookCount DESC;

-- 7.3: Тільки активні замовлення (останніх 90 днів)
SELECT 
  OrderID,
  OrderDate,
  ClientName,
  Status,
  DATEDIFF(CURDATE(), OrderDate) AS DaysOld
FROM Orders
WHERE OrderDate >= DATE_SUB(CURDATE(), INTERVAL 90 DAY)
ORDER BY OrderDate DESC;


-- ===============================
-- ЗАДАЧА 8: Складні вирази для забезпечення якості даних
-- ===============================

-- 8.1: Перевірка цілісності email
SELECT 
  Name,
  Email,
  CASE
    WHEN Email IS NULL THEN 'MISSING'
    WHEN INSTR(Email, '@') = 0 THEN 'INVALID - No @'
    WHEN INSTR(Email, '.') < INSTR(Email, '@') THEN 'INVALID - No domain'
    ELSE 'VALID'
  END AS EmailQuality
FROM Authors;

-- 8.2: Перевірка контрактів
SELECT 
  ContractID,
  StartDate,
  EndDate,
  CASE
    WHEN EndDate IS NULL THEN 'NO END DATE'
    WHEN EndDate < StartDate THEN 'INVALID - END BEFORE START'
    WHEN DATEDIFF(EndDate, StartDate) < 0 THEN 'INVALID'
    WHEN DATEDIFF(EndDate, StartDate) > 3650 THEN 'LONG TERM (>10 years)'
    ELSE 'VALID'
  END AS ContractQuality
FROM Contracts;

-- 8.3: Аудит замовлень
SELECT 
  OrderID,
  OrderDate,
  ClientName,
  COUNT(oi.OrderItemID) AS ItemCount,
  ROUND(SUM(oi.Quantity * oi.UnitPrice), 2) AS Total,
  CASE
    WHEN COUNT(oi.OrderItemID) = 0 THEN 'NO ITEMS'
    WHEN SUM(oi.Quantity * oi.UnitPrice) = 0 THEN 'ZERO VALUE'
    ELSE 'OK'
  END AS AuditStatus
FROM Orders o
LEFT JOIN OrderItem oi ON o.OrderID = oi.OrderID
GROUP BY o.OrderID, o.OrderDate, o.ClientName
ORDER BY OrderDate DESC;
