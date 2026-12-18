DROP TRIGGER enforce_min_stock_amount_for_cumulated_childs_INS;
CREATE TRIGGER enforce_min_stock_amount_for_cumulated_childs_INS AFTER INSERT ON products
BEGIN
	/*
		When a parent product has cumulate_min_stock_amount_of_sub_products enabled,
		its sub products (over all nesting levels) should not have any min_stock_amount
	*/

	UPDATE products
	SET min_stock_amount = 0
	WHERE id IN (
			WITH RECURSIVE descendants(id) AS (
				SELECT p_child.id
				FROM products p_parent
				JOIN products p_child
					ON p_child.parent_product_id = p_parent.id
				WHERE p_parent.id = NEW.id
					AND IFNULL(p_parent.cumulate_min_stock_amount_of_sub_products, 0) = 1

				UNION

				SELECT p.id
				FROM products p
				JOIN descendants d
					ON p.parent_product_id = d.id
			)
			SELECT id
			FROM descendants
			)
		AND min_stock_amount > 0;
END;

DROP TRIGGER enforce_min_stock_amount_for_cumulated_childs_UPD;
CREATE TRIGGER enforce_min_stock_amount_for_cumulated_childs_UPD AFTER UPDATE ON products
BEGIN
	/*
		When a parent product has cumulate_min_stock_amount_of_sub_products enabled,
		its sub products (over all nesting levels) should not have any min_stock_amount
	*/

	UPDATE products
	SET min_stock_amount = 0
	WHERE id IN (
			WITH RECURSIVE descendants(id) AS (
				SELECT p_child.id
				FROM products p_parent
				JOIN products p_child
					ON p_child.parent_product_id = p_parent.id
				WHERE p_parent.id = NEW.id
					AND IFNULL(p_parent.cumulate_min_stock_amount_of_sub_products, 0) = 1

				UNION

				SELECT p.id
				FROM products p
				JOIN descendants d
					ON p.parent_product_id = d.id
			)
			SELECT id
			FROM descendants
			)
		AND min_stock_amount > 0;
END;
