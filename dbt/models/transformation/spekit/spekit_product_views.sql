{{ config({
    "schema": "spekit",
    "tags": ["daily", "spekit"]
  })
}}

select
    view_id as view_id,
    view_date::date as view_date,
    user_id_custom_sql_query_1_ as user_id,
    spek_id as spek_id
from
  {{ source('spekit', 'product_usage_views') }}
