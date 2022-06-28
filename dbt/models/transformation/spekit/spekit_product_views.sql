{{ config({
    "schema": "spekit",
    "tags": ["daily"]
  })
}}

select
    view_id,
    view_date,
    user_id_custom_sql_query_1_ as user_id,
    spek_id
from
  {{ source('spekit', 'product_usage_views') }}
