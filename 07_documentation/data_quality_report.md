# Data quality report

## Cleaning results
| Table | Raw rows | Clean rows | Excluded |
|---|---:|---:|---:|
| suppliers | 10 | 10 | 0 |
| products | 80 | 80 | 0 |
| stores | 4 | 4 | 0 |
| customers | 121 | 120 | 1 |
| orders | 500 | 500 | 0 |
| order_items | 1505 | 1501 | 4 |
| inventory | 320 | 317 | 3 |
| Total | 2540 | 2532 | 8 |

## Exceptions and decisions
- Customer 50016: identical duplicate removed. Missing email retained rather than invented.
- Orders: two missing customer IDs retained; no customer identity inferred.
- Order items: excluded 90020 (zero quantity), 90050 (negative price), 90100 (discount 1.5), 90150 (missing product ID).
- Inventory: excluded 30010 (negative quantity), 30025 (invalid store 99), 30040 (missing quantity).
- Minor customer name capitalization inconsistency remains a possible improvement.

## Revenue investigation
Completed order 70048 has no valid line items after cleaning. Raw item 90150 has quantity 3, unit price 429.59 and discount 0.10, but no product ID. Another product has the same price; price alone is insufficient to establish identity. The item remains excluded. Potential unverified revenue is $1,159.89, not included in reported revenue. This explains why 383 completed orders coexist with 382 completed orders having valid line items.

## Validation status
Clean counts and ten SQL/Power BI KPIs were reconciled in the development environment. Raw files were preserved. Independent reproduction from a fresh database remains deferred.
