-- When a product has disable_direct_consume enabled, it should also not be opened directly,
-- so disable_open is always enabled for it (the product edit page locks that option)

UPDATE products
SET disable_open = 1
WHERE disable_direct_consume = 1
	AND disable_open = 0;

CREATE TRIGGER enforce_disable_open_for_disable_direct_consume_INS AFTER INSERT ON products
WHEN NEW.disable_direct_consume = 1 AND NEW.disable_open = 0
BEGIN
	UPDATE products
	SET disable_open = 1
	WHERE id = NEW.id;
END;

CREATE TRIGGER enforce_disable_open_for_disable_direct_consume_UPD AFTER UPDATE ON products
WHEN NEW.disable_direct_consume = 1 AND NEW.disable_open = 0
BEGIN
	UPDATE products
	SET disable_open = 1
	WHERE id = NEW.id;
END;
