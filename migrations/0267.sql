DROP VIEW stock_missing_products;
CREATE VIEW stock_missing_products
AS

SELECT *
FROM (

-- Products WITHOUT sub products where the amount of the sub products SHOULD NOT be cumulated
SELECT
	p.id,
	MAX(p.name) AS name,
	p.min_stock_amount - IFNULL(SUM(s.amount), 0) + (CASE WHEN p.treat_opened_as_out_of_stock = 1 THEN IFNULL(SUM(s.amount_opened), 0) ELSE 0 END) AS amount_missing,
	CASE WHEN IFNULL(SUM(s.amount), 0) > 0 THEN 1 ELSE 0 END AS is_partly_in_stock
FROM products_view p
LEFT JOIN stock_current s
	ON p.id = s.product_id
WHERE p.min_stock_amount != 0
	AND p.cumulate_min_stock_amount_of_sub_products = 0
	AND p.has_sub_products = 0
	AND p.parent_product_id IS NULL
	AND IFNULL(p.active, 0) = 1
GROUP BY p.id

UNION

-- Parent products WITH sub products where the amount of the sub products SHOULD be cumulated
SELECT
	p.id,
	MAX(p.name) AS name,
	SUM(sub_p.min_stock_amount) - IFNULL(SUM(s.amount_aggregated), 0) + (CASE WHEN p.treat_opened_as_out_of_stock = 1 THEN IFNULL(SUM(s.amount_opened_aggregated), 0) ELSE 0 END) AS amount_missing,
	CASE WHEN IFNULL(SUM(s.amount), 0) > 0 THEN 1 ELSE 0 END AS is_partly_in_stock
FROM products_view p
JOIN products_resolved pr
	ON p.id = pr.parent_product_id
JOIN products sub_p
	ON pr.sub_product_id = sub_p.id
LEFT JOIN stock_current s
	ON pr.sub_product_id = s.product_id
WHERE sub_p.min_stock_amount != 0
	AND p.cumulate_min_stock_amount_of_sub_products = 1
	AND IFNULL(p.active, 0) = 1
GROUP BY p.id

UNION

-- Products in a parent product hierarchy where the amount SHOULD NOT be cumulated into a parent product
-- (sub products and parent products without accumulation, over all nesting levels, each listed once)
SELECT
	sub_p.id,
	sub_p.name,
	sub_p.min_stock_amount - IFNULL(s.amount_aggregated, 0) + (CASE WHEN p.treat_opened_as_out_of_stock = 1 THEN IFNULL(s.amount_opened_aggregated, 0) ELSE 0 END) AS amount_missing,
	CASE WHEN IFNULL(s.amount, 0) > 0 THEN 1 ELSE 0 END AS is_partly_in_stock
FROM products sub_p
JOIN products p -- The direct parent product or the product itself when it has no parent product
	ON IFNULL(sub_p.parent_product_id, sub_p.id) = p.id
LEFT JOIN stock_current s
	ON sub_p.id = s.product_id
WHERE sub_p.min_stock_amount != 0
	AND IFNULL(sub_p.active, 0) = 1
	AND IFNULL(p.active, 0) = 1
	-- Only products in a parent product hierarchy (others are handled by the first part)
	AND (
		sub_p.parent_product_id IS NOT NULL
		OR EXISTS(SELECT 1 FROM products px WHERE px.parent_product_id = sub_p.id)
		)
	-- Accumulating parent products are handled by the second part
	AND NOT (
		EXISTS(SELECT 1 FROM products px WHERE px.parent_product_id = sub_p.id)
		AND sub_p.cumulate_min_stock_amount_of_sub_products = 1
		)
	-- Sub products (over all nesting levels) of accumulating parent products can't be missing themselves
	AND NOT EXISTS(
		SELECT 1
		FROM products_resolved pr
		JOIN products p_acc
			ON pr.parent_product_id = p_acc.id
		WHERE pr.sub_product_id = sub_p.id
			AND pr.parent_product_id != pr.sub_product_id
			AND p_acc.cumulate_min_stock_amount_of_sub_products = 1
		)
) x
WHERE x.amount_missing > 0;
