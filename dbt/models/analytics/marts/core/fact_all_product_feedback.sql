-- fact_all_product_feedback.sql

{{ config(
    schema = 'core',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = 'table',
    unique_key = 'unique_id',
    tags = ['daily', 'product']
) }}

with final as (
    select
        af.*,
        ca.category is not null as has_ai_category,
        ca.summary,
        ca.category,
        ca.method_used,
        ca.saved_at
    from
        {{ ref('int_all_product_feedback') }} as af
        left join {{ ref('stg_data_science_deel__immigration_ticket_categorisation') }} as ca
            on af.unique_key = ca.unique_key
)

select *
from final
