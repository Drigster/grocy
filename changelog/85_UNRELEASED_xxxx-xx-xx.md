### New Feature: Multiple parent product nesting levels

- Parent products can now have a parent product themselves, so products can be organized in hierarchies of any depth (e.g. "Energy drink" => "Red Bull" => "Red Bull Ice Edition 250ml")
  - All parent product related features work over all nesting levels: aggregated stock amounts, "Accumulate sub products min. stock amount" (now applies to all sub products below, not only to the direct ones) and sub product substitution (when consuming or for recipe ingredients)
  - A product can't be a sub product of one of its own sub products

### Stock

- Fixed that consuming or opening a parent product with sub product substitution (e.g. on the consume page or via the stock overview page) failed when the parent product itself had not enough own stock
- Fixed that the opened amount of a parent product (aggregated over its sub products) was wrong when its sub products use a different quantity unit than the parent product
