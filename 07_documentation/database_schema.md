# Database schema

Platform: Microsoft SQL Server. Portfolio database: `RetailAnalyticsDB`. The original development database uses a different spelling; select the appropriate database context before executing queries.

## Relational model
| Table | Primary key | Other key columns | Clean rows |
|---|---|---|---:|
| suppliers | supplier_id | — | 10 |
| products | product_id | supplier_id | 80 |
| stores | store_id | — | 4 |
| customers | customer_id | — | 120 |
| orders | order_id | store_id, customer_id | 500 |
| order_items | order_item_id | order_id, product_id | 1501 |
| inventory | inventory_id | product_id, store_id | 317 |
| **Total** | | | **2532** |

```mermaid
erDiagram
    suppliers ||--o{ products : supplies
    stores ||--o{ orders : receives
    customers o|--o{ orders : places
    orders ||--o{ order_items : contains
    products ||--o{ order_items : sold_as
    products ||--o{ inventory : stocked_as
    stores ||--o{ inventory : holds
```

## Data flow
Import the seven CSV files into corresponding `raw_` staging tables. Profile and clean them, then load parent tables before dependent tables. Validate counts and referential integrity before analysis. See `../01_database_creation/create_database.sql` for the intended physical schema and `../03_data_cleaning/` for cleaning and validation logic.

The published scripts have not been independently replayed from an empty database.
