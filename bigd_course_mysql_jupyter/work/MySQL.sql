-- База данных sakila - учебна база от разработчиков mysql. Она описывает работу вымышленного магазина проката DVD-дисков. Структура базы описана в файле sakila-en.a4.pdf.

-- 01 Получите список актёров, чьи фамилии - 'WILLIAMS' или 'DAVIS', а затем найдите в нём имя, начинающиеся на 'J'. Запишите имя и фамилию этого актёра.

-- Ваш код:
SELECT first_name, last_name
FROM actor
WHERE last_name IN ('WILLIAMS', 'DAVIS') AND first_name LIKE 'J%';

-- Ваш ответ: JENNIFER DAVIS


-- 02 Получите список выдачи дисков в прокат (таблица rental) от 5 июля 2005 года. Чтобы игнорировать время выдачи, можно использовать функцию date(). Определите, какой заказ из этого списка был возвращён самым последним. Запишите дату.

-- Ваш код:

SELECT MAX(return_date)
FROM rental
WHERE DATE(rental_date) = '2005-07-05';

-- Ваш ответ: 2005-07-15 02:31:19


-- 03 Создайте запрос, который находит всех клиентов, начальные буквы фамилий которых находятся между 'AN' и AT'. Отсортируйте вывод по именам.

-- Ваш код:

SELECT first_name, last_name
FROM customer
WHERE last_name >= 'AN'
  AND last_name < 'AU'
ORDER BY first_name;

-- Ваш ответ: 
-- BEATRICE	ARNOLD
-- CARL	ARTIS
-- DARRYL	ASHCRAFT
-- HARRY	ARCE
-- IDA	ANDREWS
-- JORDAN	ARCHULETA
-- JOSE	ANDREW
-- KENT	ARSENAULT
-- LISA	ANDERSON
-- MELANIE	ARMSTRONG
-- OSCAR	AQUINO
-- TYRONE	ASHER


-- 04 Создайте запрос, который находит всех клиентов, в фамилиях которых содержатся буква А во второй позиции и буква W — в любом месте после А. Отсортируйте результат по фамилиям. Если не знаете как это сделать, ищите информацию об использовании в запросах подстановочных знаков.

-- Ваш код:

SELECT first_name, last_name
FROM customer
WHERE last_name LIKE '_A%W%'
ORDER BY last_name;

-- Ваш ответ:

-- KAY	CALDWELL
-- JOHN	FARNSWORTH
-- JILL	HAWKINS
-- LEE	HAWKS
-- LAURIE	LAWRENCE
-- JEANNE	LAWSON
-- LAWRENCE	LAWTON
-- SAMUEL	MARLOW
-- ERICA	MATTHEWS

-- 05 Используя таблицы rental и customer среди клиентов, вернувших заказ 7 июля 2005 года найдите электронную почту того, кто продержал заказ дольше всех.

-- Ваш код:

SELECT customer.email
FROM rental
JOIN customer
    ON rental.customer_id = customer.customer_id
WHERE DATE(rental.return_date) = '2005-07-07'
ORDER BY TIMESTAMPDIFF(SECOND, rental.rental_date, rental.return_date) DESC
LIMIT 1;

-- Ваш ответ: TOMMY.COLLAZO@sakilacustomer.org


-- 06 Среди клиентов, разовый платёж которых за заказ был более 11 долларов и менее 12 найдите имя того, чья фамилия 'GILBERT'

-- Ваш код:

SELECT first_name, last_name
FROM customer
JOIN payment
	ON customer.customer_id = payment.customer_id
WHERE payment.amount > 11 
	AND payment.amount < 12 
	AND customer.last_name = 'GILBERT';


-- Ваш ответ: TANYA	GILBERT


-- 07 Постройте объединение таблиц customer, address и city и найдите имя, адрес и город клиента с фамилией 'JOHNSTON' из Калифорнии.

-- Ваш код:

SELECT c.first_name, a.address, ci.city
FROM customer AS c
JOIN address AS a
    ON c.address_id = a.address_id
JOIN city AS ci
    ON a.city_id = ci.city_id
WHERE c.last_name = 'JOHNSTON'
  AND a.district = 'California';

-- Ваш ответ: KRISTIN	226 Brest Manor	Sunnyvale


-- 08 Напишите запрос, который выводил бы названия всех фильмов, начинающиеся с буквы 'B', в которых играл актер с именем KARL.

-- Ваш код:

SELECT f.title
FROM film AS f
JOIN film_actor AS fa
    ON f.film_id = fa.film_id
JOIN actor AS a
    ON fa.actor_id = a.actor_id
WHERE f.title LIKE 'B%'
  AND a.first_name = 'KARL';

-- Ваш ответ:

-- BOUND CHEAPER
-- BOWFINGER GABLES
-- BUNCH MINDS

-- 09 Используя таблицы rental и customer и функцию extract() найдите фамилию клиентки по имени JANET, которая в брала диски в августе и вернула в сентябре. Возможно для проверки и сравнения месяцев потребуется задействовать секцию having.

-- Ваш код:

SELECT DISTINCT c.last_name
FROM customer AS c
JOIN rental AS r
    ON c.customer_id = r.customer_id
WHERE c.first_name = 'JANET'
  AND EXTRACT(MONTH FROM r.rental_date) = 8
  AND EXTRACT(MONTH FROM r.return_date) = 9;

-- Ваш ответ: PHILLIPS


-- 10 Используя таблицу payment, подсчитайте количество платежей, которые сделал каждый клиент и общую уплаченную каждым клиентом сумму. Выполните упорядочивание результатов запроса по убыванию уплаченной суммы и ограничьте вывод тремя первыми записями.

-- Ваш код:

SELECT
    customer_id,
    COUNT(*) AS payment_count,
    SUM(amount) AS total_amount
FROM payment
GROUP BY customer_id
ORDER BY total_amount DESC
LIMIT 3;

-- Ваш ответ:

-- 526	45	221.55
-- 148	46	216.54
-- 144	42	195.58

-- 11 Модифицируйте предыдущий запрос так, чтобы он дополнительно выдавал имена и фамилии трёх клиентов с наибольшими суммарными платежами.

-- Ваш код:

SELECT c.first_name,
	c.last_name,
    COUNT(*) AS payment_count,
    SUM(amount) AS total_amount
FROM payment AS p
JOIN customer AS c
	ON p.customer_id = c.customer_id  
GROUP BY p.customer_id
ORDER BY total_amount DESC
LIMIT 3;

-- Ваш ответ:

-- KARL	SEAL	45	221.55
-- ELEANOR	HUNT	46	216.54
-- CLARA	SHAW	42	195.58

