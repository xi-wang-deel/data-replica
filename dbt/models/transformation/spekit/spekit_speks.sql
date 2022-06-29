{{ config({
    "schema": "spekit",
    "tags": ["daily", "spekit"]
  })
}}

select distinct
    spek_id as spek_id,
    spek_created_date::date as spek_created_date,
    spek_last_edited_date::date as spek_last_edited_date,
    spek_name,
    spek_type,
    spek_topics
from
  {{ source('spekit', 'product_usage_views') }}
