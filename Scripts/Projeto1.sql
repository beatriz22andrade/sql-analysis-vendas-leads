-- (Query 1) Receita, leads, conversão e ticket médio mês a mês
-- Colunas: mês, leads (#), vendas (#), receita (k, R$), conversão (%), ticket médio (k, R$)
-- Utiliza CTE para melhor organização e visualização do que se pede
with 
	leads as (
		select
			date_trunc('month', visit_page_date)::date as visit_page_month,
			count(*) as visit_page_count
		from sales.funnel
		group by visit_page_month
		order by visit_page_month
	),
	
	payments as (
		select
			date_trunc('month', fun.paid_date)::date as paid_month,
			count(fun.paid_date) as paid_count,
			sum(pro.price * (1+fun.discount)) as receita
		from sales.funnel as fun
		left join sales.products as pro
			on fun.product_id = pro.product_id
		where fun.paid_date is not null
		group by paid_month
		order by paid_month
	)
	
select
	leads.visit_page_month as "mês",
	leads.visit_page_count as "leads (#)",
	payments.paid_count as "vendas (#)",
	(payments.receita/1000) as "receita (k, R$)",
	(payments.paid_count::float/leads.visit_page_count::float) as "conversão (%)",
	(payments.receita/payments.paid_count/1000) as "ticket médio (k, R$)"
from leads
left join payments
	on leads.visit_page_month = paid_month

-- (Query 2) Estados que mais venderam
-- Colunas: país, estado, vendas (#)

SELECT
	'Brasil' AS pais,
	cus.state AS estado,
	COUNT(fun.paid_date) AS "vendas (#)"
FROM sales.funnel AS fun
LEFT JOIN sales.customers AS cus
	ON fun.customer_id = cus.customer_id
WHERE paid_date BETWEEN '2021-08-01' AND '2021-08-31'
GROUP BY pais, estado
ORDER BY "vendas (#)" DESC
LIMIT 5

-- (Query 3) Marcas que mais venderam no mês
-- Colunas: marca, vendas (#)

SELECT 
	pro.brand,
	COUNT(fun.paid_date) AS "vendas (#)"
FROM sales.funnel AS fun
LEFT JOIN sales.products AS pro
	ON fun.product_id = pro.product_id
WHERE paid_date BETWEEN '2021-08-01' AND '2021-08-31'
GROUP BY pro.brand
ORDER BY "vendas (#)" DESC
LIMIT 5

-- (Query 4) Lojas que mais venderam
-- Colunas: loja, vendas (#)

SELECT 
	sto.store_name AS loja,
	COUNT(fun.paid_date) AS "vendas (#)"
FROM sales.stores AS sto
LEFT JOIN sales.funnel AS fun
	ON sto.store_id = fun.store_id
WHERE paid_date BETWEEN '2021-08-01' AND '2021-08-31'
GROUP BY loja
ORDER BY "vendas (#)" DESC
LIMIT 5

-- (Query 5) Dias da semana com maior número de visitas ao site
-- Colunas: dia_semana, dia da semana, visitas (#)

SELECT
	EXTRACT('dow' FROM visit_page_date) AS dia_semana,
	CASE 
		WHEN EXTRACT('dow' FROM visit_page_date) = 0 THEN 'domingo'
		WHEN EXTRACT('dow' FROM visit_page_date) = 1 THEN 'segunda'
		WHEN EXTRACT('dow' FROM visit_page_date) = 2 THEN 'terça'
		WHEN EXTRACT('dow' FROM visit_page_date) = 3 THEN 'quarta'
		WHEN EXTRACT('dow' FROM visit_page_date) = 4 THEN 'quinta'
		WHEN EXTRACT('dow' FROM visit_page_date) = 5 THEN 'sexta'
		WHEN EXTRACT('dow' FROM visit_page_date) = 6 THEN 'sabado'
		ELSE null
		END AS "dia_da_semana",
	COUNT(*) AS "visitas (#)"
FROM sales.funnel
WHERE visit_page_date BETWEEN '2021-08-01' AND '2021-08-31'
GROUP BY dia_semana
ORDER BY dia_semana
