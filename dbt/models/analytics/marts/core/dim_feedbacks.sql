-- dim_feedbacks.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    unique_key = 'feedback_id',
    tags = ['hourly', 'product']
) }}

with final as (
    select
        feedback_id,
        profile_id,
        contract_id,
        topic,
        text,
        user_type,
        country,
        category_type,
        created_at,
        deleted_at,
        updated_at,
        _fivetran_synced
    from {{ ref('stg_deel_public__feedbacks') }}
)

select *
from final
