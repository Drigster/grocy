-- Prevent cyclic parent product references (e.g. A => B => A),
-- needed before more than one nesting level can be allowed

CREATE TRIGGER prevent_cyclic_parent_product_INS BEFORE INSERT ON products
WHEN NEW.parent_product_id IS NOT NULL
	AND NEW.parent_product_id != NEW.id -- Self references are handled by prevent_self_referenced_parent_product_*
BEGIN
	SELECT CASE WHEN NEW.id IN (
		WITH RECURSIVE ancestors(id) AS (
			SELECT NEW.parent_product_id

			UNION

			SELECT p.parent_product_id
			FROM products p
			JOIN ancestors a
				ON p.id = a.id
			WHERE p.parent_product_id IS NOT NULL
		)
		SELECT id
		FROM ancestors
	) THEN RAISE(ABORT, 'A product cannot be a sub product of one of its own sub products') END;
END;

CREATE TRIGGER prevent_cyclic_parent_product_UPD BEFORE UPDATE ON products
WHEN NEW.parent_product_id IS NOT NULL
	AND NEW.parent_product_id != NEW.id -- Self references are handled by prevent_self_referenced_parent_product_*
BEGIN
	SELECT CASE WHEN NEW.id IN (
		WITH RECURSIVE ancestors(id) AS (
			SELECT NEW.parent_product_id

			UNION

			SELECT p.parent_product_id
			FROM products p
			JOIN ancestors a
				ON p.id = a.id
			WHERE p.parent_product_id IS NOT NULL
		)
		SELECT id
		FROM ancestors
	) THEN RAISE(ABORT, 'A product cannot be a sub product of one of its own sub products') END;
END;
