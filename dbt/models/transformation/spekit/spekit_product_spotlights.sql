{{ config({
    "schema": "spekit",
    "tags": ["daily", "spekit"]
  })
}}

select
    unique_id as unique_id,
    user_id as user_id,
    spotlight_id as spotlight_id,
    total_views::number as total_views,
    total_snoozes::number as total_snoozes,
    total_engagements::number as total_engagements,
    last_viewed::date as last_viewed_date,
    last_snoozed::date as last_snoozed_date,
    last_engaged::date as last_engaged_date
from
  {{ source('spekit', 'product_usage_spotlights') }}