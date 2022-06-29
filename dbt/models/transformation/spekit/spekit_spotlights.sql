{{ config({
    "schema": "spekit",
    "tags": ["daily", "spekit"]
  })
}}

select distinct
    spotlight_id as spotlight_id,
    spotlight_created_date::date as spotlight_created_date,
    spotlight_name,
    status,
    teams_assigned_to_spot
from
  {{ source('spekit', 'product_usage_spotlights') }}