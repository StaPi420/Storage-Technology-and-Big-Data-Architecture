-- 01 Получите список районов Нью-Йорка, при поездке из которых суммарная оплата наличными за всё время наблюдения составила более $500000. При суммировании учитывайте только положительные суммы оплаты поездки.

-- Ваш код:

SELECT
    pickup_ntaname,
    SUM(total_amount) AS payment_sum
FROM trips
WHERE
    payment_type = 1
    AND total_amount > 0
GROUP BY pickup_ntaname
HAVING payment_sum > 500000
ORDER BY payment_sum desc

--Airport	1632800.5515971184
--Midtown-Midtown South	1621214.3373175263
--Hudson Yards-Chelsea-Flatiron-Union Square	951017.9885969162
--West Village	705811.078517437
--Turtle Bay-East Midtown	660958.9687373638
--SoHo-TriBeCa-Civic Center-Little Italy	525259.1582808495

-- 02 В какое время суток предпочитают расплачиваться картой и в какое время наличными? Постройте два запроса со средней суммой оплаты в зависимости от времени суток для оплат картой и наличными. При суммировании учитывайте только положительные суммы оплаты поездки.

-- Ваш код:

SELECT
    toHour(pickup_datetime) AS hour,
    AVG(total_amount) AS avg_amount
FROM trips
WHERE
    payment_type = 1
    AND total_amount > 0
GROUP BY hour
ORDER BY hour

--0	18.0505837724953
--1	17.328465128758122
--2	16.9290776971136
--3	17.567525832517983
--4	21.032574626745152
--5	23.77963493502633
--6	18.52954267088522
--7	16.290199890321354
--8	16.684096903746738
--9	16.715271517199007
--10	17.199346794669083
--11	17.71189999764203
--12	17.666080053651353
--13	17.99605487847608
--14	18.660250709392294
--15	19.09946661225816
--16	19.51499649624013
--17	18.54868943750444
--18	17.403122873483337
--19	16.898777862682355
--20	17.03675105000596
--21	17.730667574764674
--22	18.152602551847345
--23	18.594143669904078

SELECT
    toHour(pickup_datetime) AS hour,
    AVG(total_amount) AS avg_amount
FROM trips
WHERE
    payment_type = 2
    AND total_amount > 0
GROUP BY hour
ORDER BY hour

--0	14.066097885914688
--1	13.751283618340025
--2	13.955628551650877
--3	14.57209554330829
--4	15.977490376275364
--5	15.246075240059616
--6	12.612209028082386
--7	12.561240379029668
--8	12.908055421078629
--9	12.87793126874675
--10	13.00989194867485
--11	13.400707109134396
--12	13.223451987614254
--13	13.697077932319765
--14	14.206935617031
--15	19.523483975934415
--16	14.708015370552708
--17	14.208887972456719
--18	13.585291291588694
--19	13.141877049853173
--20	13.047637989762125
--21	13.064089731576965
--22	13.64808448973374
--23	14.013833446381417

-- 03 Какие виды оплаты предпочитают компании из нескольких пассажиров? Получите списки вариантов оплаты, используемых пассажирами, в зависимости от их количества. Исключите случаи, когда число пассажиров меньше 2. Компании из скольки человек предпочитают оплату наличными?

-- Ваш код:

SELECT
    passenger_count,
    countIf(payment_type = 2) AS cash_count,
    countIf(payment_type = 1) AS card_count
FROM trips
WHERE passenger_count >= 2
GROUP BY passenger_count
ORDER BY passenger_count

--2	58027	84621
--3	19203	24280
--4	10940	10796
--5	20873	34114
--6	13812	22163
--7	0	1
--8	1	1
--9	1	0

-- 04 Постройте граф поездок - в первой колонке выведите район отправления, а во второй - список районов прибытия. Исключите из рассмотрения записи, в который районы отправления или прибытия не указаны. Таблицу отсортируй по убыванию длины списка прибытия.

-- Ваш код:

SELECT
    pickup_ntaname,
    groupUniqArray(dropoff_ntaname) AS dropoff_areas
FROM trips
WHERE
    pickup_ntaname IS NOT NULL
    AND pickup_ntaname != ''
    AND dropoff_ntaname IS NOT NULL
    AND dropoff_ntaname != ''
GROUP BY pickup_ntaname
ORDER BY length(dropoff_areas) DESC

-- 05 Для каждого района отправление найдите три наиболее частых района прибытия. Исключите из рассмотрения записи, в который районы отправления или прибытия не указаны. Используйте функцию topK.

-- Ваш код:

SELECT
    pickup_ntaname,
    topK(3)(dropoff_ntaname) AS top_dropoff_areas
FROM trips
WHERE
    pickup_ntaname IS NOT NULL
    AND pickup_ntaname != ''
    AND dropoff_ntaname IS NOT NULL
    AND dropoff_ntaname != ''
GROUP BY pickup_ntaname
ORDER BY pickup_ntaname

-- 06 Вычислите квантили уровней 0.25, 0.5, 0.75 и 1  для полной суммы оплаты поездки используя приближенную функцию quantiles и точную quantilesExact. Используя только стандартный SQL (без расширенных возможностей ClickHouse), вычислите квантиль уровня 1. Сравните результаты трёх созданных запросов. Оцените насколько приближённые квантили отличаются от точных. Проанализируйте, почему это происходит. Возможно, в этом поможет изучение упорядоченных значений суммы оплаты поездки и точных квантилей вблизи единицы.

-- Ваш код:

SELECT
    quantiles(0.25, 0.5, 0.75, 1)(total_amount) AS q
FROM trips

--8.760000228881836
--12.0
--17.799999237060547
--548.7999877929688

SELECT
    quantilesExact(0.25, 0.5, 0.75, 1)(total_amount) AS q
FROM trips

--8.76
--11.8
--17.8
--107445.09

SELECT
    MAX(total_amount) AS q1
FROM trips

--107445.09

-- 07 Создайте запрос, который вычисляет гистограмму из 10 ячеек для значений из столбца полной суммы оплаты поездки Исключите из рассмотрения отрицательные значения. Какие суммы оплаты встречаются чаще всего?

-- Ваш код:

select histogram(10)(total_amount)
FROM trips
WHERE total_amount >= 0

-- 08 В поле полной суммы оплаты поездки есть отрицательные значения. Проанализируйте связь этих отрицательных значений с другими данным в таблице. Например, выясните как положительные и отрицательные оплаты связаны с временем суток поездок и районами начала и окончания. Ответьте на вопрос - можно ли считать это потерями таксистов, например, вследствие ограблений, или вероятнее всего это просто ошибочные данные.

-- Ваш код:

SELECT
    count() AS total_trips,
    countIf(total_amount < 0) AS negative_trips,
    countIf(total_amount > 0) AS positive_trips,
    countIf(total_amount = 0) AS zero_trips,
    countIf(total_amount < 0) / count() * 100 AS negative_percent
FROM trips


SELECT
    toHour(pickup_datetime) AS hour,
    countIf(total_amount < 0) AS negative_trips,
    countIf(total_amount > 0) AS positive_trips,
    round(
        negative_trips / (negative_trips + positive_trips) * 100,
        2
    ) AS negative_percent
FROM trips
GROUP BY hour
ORDER BY hour

SELECT
    pickup_ntaname,
    countIf(total_amount < 0) AS negative_trips,
    countIf(total_amount > 0) AS positive_trips,
    round(
        negative_trips / (negative_trips + positive_trips) * 100,
        2
    ) AS negative_percent
FROM trips
WHERE pickup_ntaname IS NOT NULL
    AND pickup_ntaname != ''
GROUP BY pickup_ntaname
HAVING negative_trips > 0
ORDER BY negative_percent desc

