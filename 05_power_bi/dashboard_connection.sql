-- Retail Sales & Inventory Analytics | Connection discovery
-- Select the intended database in SSMS before running.
-- Use results to configure Power BI SQL Server connector.
-- Do not publish actual server names or credentials.
SELECT
    @@SERVERNAME AS server_name,
    DB_NAME() AS database_name;