{{ config({
    "schema": "spekit",
    "tags": ["daily"]
  })
}}

select distinct
    spotlight_id,
    spotlight_created_date,
    spotlight_name,
    status,
    teams_assigned_to_spot
from
  {{ source('spekit', 'product_usage_spotlights') }}