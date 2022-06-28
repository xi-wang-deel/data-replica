{{ config({
    "schema": "spekit",
    "tags": ["daily"]
  })
}}

select
    unique_id,
    user_id,
    spotlight_id,
    total_views,
    total_snoozes,
    total_engagements,
    last_viewed as last_viewed_date,
    last_snoozed as last_snoozed_date,
    last_engaged as last_engaged_date
from
  {{ source('spekit', 'product_usage_spotlights') }}