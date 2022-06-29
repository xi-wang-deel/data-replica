{{ config({
    "schema": "spekit",
    "tags": ["daily", "spekit"]
  })
}}

select
    search_id as search_id,
    search_date::date as search_date,
    user_id_ as user_id,
    keywords
from
  {{ source('spekit', 'product_usage_searches') }}
