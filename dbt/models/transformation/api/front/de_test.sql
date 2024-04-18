-- de_test.sql

{{ config(
  materialized='incremental'
) }}

select *
from (
    values (1, 122)
) as de_test (customer_id, total_order_amount)
