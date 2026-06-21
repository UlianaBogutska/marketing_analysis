--Перевірка кількості рядків у таблицях
SELECT COUNT(*) AS total_rows 
FROM users;

SELECT COUNT(*) AS total_rows 
FROM spend;

--Перевірка унікального ідентифікатора
SELECT id_user, COUNT(*)
FROM users
GROUP BY id_user 
HAVING COUNT(*) > 1;

--Перевірка унікальності
SELECT date, channel, geo, COUNT(*)
FROM spend
GROUP BY date, channel, geo
HAVING COUNT(*) > 1;

-- Звірення часових інтервалів
SELECT MIN(date) AS start_date,
		MAX(date) AS end_date
FROM spend s 

SELECT MIN(registration_date) AS start_date,
		MAX(registration_date) AS end_date
FROM users u 

-- Валідація фінансових полів
SELECT COUNT(*) 
FROM users
WHERE (is_payer = 0 AND (revenue_7d > 0 OR revenue_90d > 0))
OR revenue_7d > revenue_90d;

-- Перевірка незрілих когорт
SELECT MIN(registration_date) AS min_date,
		MAX(u.registration_date) AS max_date
FROM users u 
WHERE u.revenue_7d > u.revenue_90d 

-- Агрегація даних для подальшого об'єднання

WITH agr_users AS (SELECT registration_date,
		COUNT(id_user) AS new_users,
		SUM(is_payer ) AS payers,
		channel,
		geo,
		device_os,
		SUM(revenue_7d) AS revenue_7d,
		SUM(revenue_90d) AS revenue_90d
FROM users
GROUP BY registration_date, channel, geo
)
SELECT 	a.registration_date,
		a.new_users,
		a.payers,
		a.channel,
		a.geo,
		a.device_os,
		a.revenue_7d,
		a.revenue_90d,
		a.revenue_7d/NULLIF(a.payers,0) AS arppu_7d,
		a.revenue_90d/NULLIF(a.payers, 0) AS arppu_90d,
		a.revenue_7d/NULLIF(s.spend, 0) AS roas_7d,
		a.revenue_90d/NULLIF(s.spend, 0) AS roas_90d,
		a.payers * 100.0 /NULLIF(a.new_users, 0) AS conversion_rate,
		s.spend/NULLIF(a.payers, 0) AS cac,
		s.spend
FROM spend s 
LEFT JOIN agr_users a ON s.date = a.registration_date
				AND s.channel = a.channel
				AND s.geo = a.geo




		
