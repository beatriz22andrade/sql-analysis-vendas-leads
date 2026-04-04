-- (Query 1) Gênero dos leads
-- Colunas: gênero, leads(#)  
-- (Utilizando LOWER() para tratamento de dados) para garantir a busca
SELECT * FROM temp_tables.ibge_gender

SELECT
	CASE
		WHEN gen.gender = 'male' THEN 'homens'
		WHEN gen.gender = 'female' THEN 'mulheres'
		ELSE NULL 
		END AS "gênero",
	COUNT(*) AS "leads(#)"
FROM sales.customers AS cus
LEFT JOIN temp_tables.ibge_genders AS gen
	ON LOWER(cus.first_name) = LOWER(gen.first_name)
GROUP BY "gênero"

-- (Query 2) Status profissional dos leads
-- Colunas: status profissional, leads (%)
-- Utilizando :: para conversão de unidades
SELECT
	CASE
		WHEN professional_status = 'freelancer' THEN 'freelancer'
		WHEN professional_status = 'retired' THEN 'aposentado(a)'
		WHEN professional_status = 'clt' THEN 'clt'
		WHEN professional_status = 'self_employed' THEN 'autônomo(a)'
		WHEN professional_status = 'other' THEN 'outros'
		WHEN professional_status = 'businessman' THEN 'empresário(a)'
		WHEN professional_status = 'civil_servant' THEN 'funcionário público'
		WHEN professional_status = 'student' THEN 'estudante'
		ELSE NULL END AS "status profissional",
	(COUNT(*):: float)/(SELECT COUNT(*) FROM sales.customers) AS "leads (%)"
FROM sales.customers
GROUP BY professional_status
ORDER BY "leads (%)"

SELECT DISTINCT professional_status FROM sales.customers

-- (Query 3) Faixa etária dos leads
-- Colunas: faixa etária, leads (%)

SELECT 
	CASE
		WHEN datediff('years', birth_date, current_date) < 20 THEN '0-20'
		WHEN datediff('years', birth_date, current_date) < 40 THEN '20-39'
		WHEN datediff('years', birth_date, current_date) < 60 THEN '40-59'
		WHEN datediff('years', birth_date, current_date) < 80 THEN '60-79'
		ELSE '+80'
		END AS "faixa etária",
	(COUNT(*):: float)/(SELECT COUNT(*) FROM sales.customers) AS "leads (%)"
FROM sales.customers
GROUP BY "faixa etária"
ORDER BY "leads (%)" DESC

-- (Query 4) Faixa salarial dos leads
-- Colunas: faixa salarial, leads (%), ordem

SELECT 
	CASE
		WHEN income < 5000 THEN '0-5000'
		WHEN income < 10000 THEN '5000-10000'
		WHEN income < 15000 THEN '10000-15000'
		WHEN income < 20000 THEN '15000-20000'
		ELSE '+20000'
		END AS "faixa salarial",
	(COUNT(*):: float)/(SELECT COUNT(*) FROM sales.customers) AS "leads (%)",
	CASE
		WHEN income < 5000 THEN 1
		WHEN income < 10000 THEN 2
		WHEN income < 15000 THEN 3
		WHEN income < 20000 THEN 4
		ELSE 5
		END AS "ordem"
FROM sales.customers
GROUP BY "faixa salarial", ordem
ORDER BY ordem 

-- (Query 5) Classificação dos veículos visitados
-- Colunas: classificação do veículo, veículos visitados (#)
-- Regra de negócio: Veículos novos tem até 2 anos e seminovos acima de 2 anos
-- Utiliza CTE para melhor organização e visualização do que se pede
WITH classificacao_veiculos AS (

	SELECT
		fun.visit_page_date,
		pro.model_year,
		EXTRACT('year' FROM visit_page_date) - pro.model_year::int AS idade_veiculo,
		CASE
			WHEN (EXTRACT('year' FROM visit_page_date) - pro.model_year::int) <=2 THEN 'novo'
			ELSE 'seminovo'
			END AS "classificação do veículo"
	FROM sales.funnel AS fun
	LEFT JOIN sales.products AS pro
		ON fun.product_id = pro.product_id

)

SELECT 
	"classificação do veículo",
	COUNT(*) AS "veículos visitados (#)"
FROM classificacao_veiculos
GROUP BY "classificação do veículo"

-- (Query 6) Idade dos veículos visitados
-- Colunas: Idade do veículo, veículos visitados (%), ordem
-- Utiliza CTE para melhor organização e visualização do que se pede
WITH faixa_idade_veiculos AS (

	SELECT
		fun.visit_page_date,
		pro.model_year,
		EXTRACT('year' FROM visit_page_date) - pro.model_year::int AS idade_veiculo,
		CASE
			WHEN (EXTRACT('year' FROM visit_page_date) - pro.model_year::int) <=2 THEN 'até 2 anos'
			WHEN (EXTRACT('year' FROM visit_page_date) - pro.model_year::int) <=4 THEN '2-4 anos'
			WHEN (EXTRACT('year' FROM visit_page_date) - pro.model_year::int) <=6 THEN '4-6 anos'
			WHEN (EXTRACT('year' FROM visit_page_date) - pro.model_year::int) <=8 THEN '6-8 anos'
			WHEN (EXTRACT('year' FROM visit_page_date) - pro.model_year::int) <=10 THEN '8-10 anos'
			ELSE 'acima de 10 anos'
			END AS "Idade do veículo",
		CASE
			WHEN (EXTRACT('year' FROM visit_page_date) - pro.model_year::int) <=2 THEN 1
			WHEN (EXTRACT('year' FROM visit_page_date) - pro.model_year::int) <=4 THEN 2
			WHEN (EXTRACT('year' FROM visit_page_date) - pro.model_year::int) <=6 THEN 3
			WHEN (EXTRACT('year' FROM visit_page_date) - pro.model_year::int) <=8 THEN 4
			WHEN (EXTRACT('year' FROM visit_page_date) - pro.model_year::int) <=10 THEN 5
			ELSE 6
			END AS "ordem"
	FROM sales.funnel AS fun
	LEFT JOIN sales.products AS pro
		ON fun.product_id = pro.product_id

)

SELECT 
	"Idade do veículo",
	COUNT(*)::float/(SELECT COUNT(*) FROM sales.funnel) AS "veículos visitados (%)",
	"ordem"
FROM faixa_idade_veiculos
GROUP BY "Idade do veículo", ordem
ORDER BY ordem

-- (Query 7) Veículos mais visitados por marca
-- Colunas: brand, model, visitas (#)

SELECT
	pro.brand,
	pro.model,
	COUNT(*) AS "visitas (#)"
FROM sales.funnel AS fun
LEFT JOIN sales.products AS pro
	ON fun.product_id = pro.product_id
GROUP BY pro.brand, pro.model
ORDER BY pro.brand, pro.model, "visitas (#)"

