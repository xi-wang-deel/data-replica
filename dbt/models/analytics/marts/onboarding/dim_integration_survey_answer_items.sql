-- dim_integration_survey_answer_items.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'onboarding',
    tags = ['hourly', 'product']
) }}

with final as (
    select
        answer_item_id,
        answer_id,
        category_value,
        selected_option_value,
        selected_option_free_text,
        created_at
    from {{ ref('stg_deel_public__integration_survey_answer_items') }}
)

select *
from final
