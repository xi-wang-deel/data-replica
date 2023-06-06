-- int_paid_platforms.sql

{{ config(
    schema = 'marketing',
    materialized = 'table',
    tags = ['google']
  ) }}

with google as (
    select * from {{ ref('int_paid_platforms_google') }}
),

-- Here we'll have a lot more platform data

final as (
    select * from google
)

select * from final
