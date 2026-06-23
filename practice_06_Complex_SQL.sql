-- ===============================
-- ПРАКТИЧНА РОБОТА 6
-- Тема: «Складні SQL вирази»
-- ===============================
-- Мета: Закріпити практичні навички використання складних SQL-конструкцій
--       та створення тригерів для перевірки бізнес-логіки
-- ===============================

USE publishing;


-- ===============================
-- ЗАДАЧА 1: Створення тригерів
-- Тригери для автоматичного контролю бізнес-логіки в таблиці Contracts
-- ===============================

-- Змінюємо роздільник команд, щоб у тілі тригера можна було використовувати крапку з комою
DELIMITER $$


-- Тригер BEFORE INSERT - перевірка нових контрактів
CREATE TRIGGER trg_contracts_bi
BEFORE INSERT ON Contracts
FOR EACH ROW
BEGIN
  -- 1️⃣ Перевірка власника контракту
  -- Контракт повинен належати або автору, або співробітнику, але не обом одночасно.
  IF (NEW.AuthorID IS NULL AND NEW.EmployeeID IS NULL)
     OR (NEW.AuthorID IS NOT NULL AND NEW.EmployeeID IS NOT NULL) THEN

    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Exactly one of AuthorID or EmployeeID must be set';
  END IF;


  -- 2️⃣ Перевірка правильності типу контракту
  -- Якщо контракт належить автору, ContractType має бути "Author".
  -- Якщо контракт належить співробітнику, ContractType має бути "Employee".
  IF (NEW.AuthorID IS NOT NULL AND NEW.ContractType <> 'Author')
     OR (NEW.EmployeeID IS NOT NULL AND NEW.ContractType <> 'Employee') THEN

    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'ContractType must match owner (Author/Employee)';
  END IF;


  -- 3️⃣ Перевірка послідовності дат
  -- Кінцева дата (EndDate) не може бути раніше дати початку (StartDate).
  IF NEW.EndDate IS NOT NULL AND NEW.EndDate < NEW.StartDate THEN

    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'EndDate must be >= StartDate';
  END IF;

END$$


-- Тригер BEFORE UPDATE - контроль змін у наявних записах
CREATE TRIGGER trg_contracts_bu
BEFORE UPDATE ON Contracts
FOR EACH ROW
BEGIN
  -- Ті ж самі перевірки, що й при INSERT
  
  IF (NEW.AuthorID IS NULL AND NEW.EmployeeID IS NULL)
     OR (NEW.AuthorID IS NOT NULL AND NEW.EmployeeID IS NOT NULL) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Exactly one of AuthorID or EmployeeID must be set';
  END IF;


  IF (NEW.AuthorID IS NOT NULL AND NEW.ContractType <> 'Author')
     OR (NEW.EmployeeID IS NOT NULL AND NEW.ContractType <> 'Employee') THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ContractType must match owner (Author/Employee)';
  END IF;


  IF NEW.EndDate IS NOT NULL AND NEW.EndDate < NEW.StartDate THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'EndDate must be >= StartDate';
  END IF;

END$$


-- Повертаємо стандартний роздільник команд
DELIMITER ;


-- ===============================
-- ЗАДАЧА 2: Тестування тригерів - Коректні вставки
-- ===============================

-- ✅ Коректна вставка - контракт з автором
INSERT INTO Contracts (AuthorID, ContractType, StartDate, EndDate)
VALUES (1, 'Author', '2025-06-01', '2025-12-31');

-- ✅ Коректна вставка - контракт зі співробітником
INSERT INTO Contracts (EmployeeID, ContractType, StartDate, EndDate)
VALUES (1, 'Employee', '2025-06-15', NULL);


-- ===============================
-- ЗАДАЧА 3: Тестування тригерів - Помилкові вставки
-- ===============================

-- ❌ ПОМИЛКА 1: Два власники одночасно
-- Це викличе помилку 45000: "Exactly one of AuthorID or EmployeeID must be set"
-- INSERT INTO Contracts (AuthorID, EmployeeID, ContractType, StartDate)
-- VALUES (1, 1, 'Author', '2025-06-01');


-- ❌ ПОМИЛКА 2: Неправильний тип контракту
-- Если AuthorID задано, то ContractType має бути 'Author', а не 'Employee'
-- Це викличе помилку: "ContractType must match owner (Author/Employee)"
-- INSERT INTO Contracts (AuthorID, ContractType, StartDate)
-- VALUES (1, 'Employee', '2025-06-01');


-- ❌ ПОМИЛКА 3: Неправильні дати (EndDate < StartDate)
-- Це викличе помилку: "EndDate must be >= StartDate"
-- INSERT INTO Contracts (AuthorID, ContractType, StartDate, EndDate)
-- VALUES (1, 'Author', '2025-12-01', '2025-01-01');


-- ❌ ПОМИЛКА 4: Жодного власника
-- Це викличе помилку: "Exactly one of AuthorID or EmployeeID must be set"
-- INSERT INTO Contracts (ContractType, StartDate, EndDate)
-- VALUES ('Author', '2025-06-01', '2025-12-31');


-- ===============================
-- ЗАДАЧА 4: Аналітична перевірка контрактів
-- ===============================

-- Перевірити всі актуальні контракти
SELECT ContractID, ContractType, StartDate, EndDate
FROM Contracts
ORDER BY StartDate DESC;

-- Контракти з авторами
SELECT c.ContractID, a.Name AS Author, c.ContractType, c.StartDate, c.EndDate
FROM Contracts c
LEFT JOIN Authors a ON c.AuthorID = a.AuthorID
WHERE c.AuthorID IS NOT NULL
ORDER BY c.StartDate DESC;

-- Контракти зі співробітниками
SELECT c.ContractID, e.Name AS Employee, c.ContractType, c.StartDate, c.EndDate
FROM Contracts c
LEFT JOIN Employees e ON c.EmployeeID = e.EmployeeID
WHERE c.EmployeeID IS NOT NULL
ORDER BY c.StartDate DESC;

-- Активні контракти (ті, що мають EndDate раніше за сьогодні, або EndDate IS NULL)
SELECT c.ContractID, 
       COALESCE(a.Name, e.Name) AS PartyName,
       c.ContractType, 
       c.StartDate, 
       c.EndDate,
       CASE 
           WHEN c.EndDate IS NULL THEN 'Active (No end date)'
           WHEN c.EndDate >= CURDATE() THEN 'Active'
           ELSE 'Expired'
       END AS Status
FROM Contracts c
LEFT JOIN Authors a ON c.AuthorID = a.AuthorID
LEFT JOIN Employees e ON c.EmployeeID = e.EmployeeID
ORDER BY c.StartDate DESC;


-- ===============================
-- ЗАДАЧА 5: Використання CASE для категоризації
-- ===============================

-- Категоризація контрактів за статусом
SELECT c.ContractID,
       COALESCE(a.Name, e.Name) AS PartyName,
       c.ContractType,
       c.StartDate,
       c.EndDate,
       CASE 
           WHEN c.EndDate IS NULL THEN 'Безстроковий'
           WHEN DATEDIFF(c.EndDate, CURDATE()) > 180 THEN 'Довгостроковий'
           WHEN DATEDIFF(c.EndDate, CURDATE()) > 30 THEN 'Середньостроковий'
           WHEN DATEDIFF(c.EndDate, CURDATE()) > 0 THEN 'Короткостроковий'
           ELSE 'Закінчився'
       END AS ContractDuration
FROM Contracts c
LEFT JOIN Authors a ON c.AuthorID = a.AuthorID
LEFT JOIN Employees e ON c.EmployeeID = e.EmployeeID
ORDER BY c.StartDate DESC;


-- ===============================
-- ЗАДАЧА 6: Умовні конструкції (IF)
-- ===============================

-- Статус контракту (активний/закінчений)
SELECT ContractID,
       IF(EndDate IS NULL, 'Активний', 'Закінчений') AS ContractStatus,
       StartDate,
       EndDate
FROM Contracts;

-- Перевірка дат контракту
SELECT ContractID,
       StartDate,
       EndDate,
       IF(EndDate IS NOT NULL, 
          CONCAT('Тривав ', DATEDIFF(EndDate, StartDate), ' днів'),
          'Контракт активний') AS Duration
FROM Contracts;


-- ===============================
-- ЗАДАЧА 7: Перевірка цілісності даних
-- ===============================

-- Перевірити, чи є в таблиці Contracts записи, де обидва FK = NULL
SELECT COUNT(*) AS BothNullCount
FROM Contracts
WHERE AuthorID IS NULL AND EmployeeID IS NULL;

-- Перевірити, чи є записи з обома FK не NULL
SELECT COUNT(*) AS BothNotNullCount
FROM Contracts
WHERE AuthorID IS NOT NULL AND EmployeeID IS NOT NULL;

-- Перевірити контракти з невідповідним ContractType
SELECT COUNT(*) AS MismatchedTypeCount
FROM Contracts c
WHERE (c.AuthorID IS NOT NULL AND c.ContractType <> 'Author')
   OR (c.EmployeeID IS NOT NULL AND c.ContractType <> 'Employee');

-- Перевірити контракти з неправильними датами (EndDate < StartDate)
SELECT COUNT(*) AS InvalidDatesCount
FROM Contracts
WHERE EndDate IS NOT NULL AND EndDate < StartDate;
