DROP VIEW products_resolved;
CREATE VIEW products_resolved
AS

/*
	Resolves parent products over any number of nesting levels:
	Lists every (ancestor, descendant) product combination
	(e.g. for A => B => C: (A, B), (A, C) and (B, C))
	plus a self reference row for every product which is a parent product itself
	or has no parent product (so exactly the same rows as before for only one nesting level)

	Only active products are listed as sub products
*/

WITH RECURSIVE ancestry(parent_product_id, sub_product_id) AS (
	SELECT
		p.parent_product_id,
		p.id
	FROM products p
	WHERE p.parent_product_id IS NOT NULL
		AND p.active = 1

	UNION

	SELECT
		p.parent_product_id,
		a.sub_product_id
	FROM ancestry a
	JOIN products p
		ON a.parent_product_id = p.id
	WHERE p.parent_product_id IS NOT NULL
)

SELECT
	parent_product_id,
	sub_product_id
FROM ancestry

UNION ALL

SELECT
	p.id AS parent_product_id,
	p.id AS sub_product_id
FROM products p
WHERE p.active = 1
	AND (
		p.parent_product_id IS NULL
		OR EXISTS(SELECT 1 FROM products p_sub WHERE p_sub.parent_product_id = p.id)
	);
