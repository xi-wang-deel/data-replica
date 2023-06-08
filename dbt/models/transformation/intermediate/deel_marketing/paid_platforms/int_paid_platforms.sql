-- int_paid_platforms.sql

{{ config(
    schema = 'marketing',
    materialized = 'table',
    tags = ['google']
  ) }}

with google as (
    select * from {{ ref('int_paid_platforms_google') }}
),

facebook as (
    select * from {{ ref('int_paid_platforms_facebook') }}
),

final as (
    select * from google
    union
    select * from facebook
)

select * from final
