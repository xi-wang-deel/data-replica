{{ config({
    "schema": "spekit",
    "tags": ["daily"]
  })
}}

select
    search_id,
    search_date,
    user_id_ as user_id,
    keywords
from
  {{ source('spekit', 'product_usage_searches') }}
