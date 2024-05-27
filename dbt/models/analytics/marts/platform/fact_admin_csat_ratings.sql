-- fact_csat_ratings.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    tags = ['hourly', 'product']
) }}

with final as (
    select
        admin_product_review_id,
        user_id,
        product,
        category,
        action,
        message,
        team_name,
        rating,
        message_category,
        created_at,
        updated_at,
        data
    from {{ ref('stg_deel_public__admin_product_reviews') }}
)

select *
from final
