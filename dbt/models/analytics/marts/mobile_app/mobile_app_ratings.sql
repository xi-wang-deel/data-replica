-- mobile_app_ratings.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobile_app',
    unique_key = 'unique_key',
    tags = ['hourly']
  )
}}

with final as (
    select
        unique_key,
        review_id,
        rating,
        review,
        store,
        last_modified_at
    from
        {{ ref('int_mobile_app__ratings') }}
)

select *
from final
