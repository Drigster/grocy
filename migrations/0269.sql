-- More than one parent product nesting level is now supported
-- (cyclic references are prevented by the prevent_cyclic_parent_product_* triggers)
DROP TRIGGER enfore_product_nesting_level;
