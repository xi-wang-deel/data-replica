-- fact_ai_copilot_responses

{{
  config(
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = 'view',
    schema = 'deel_ai',
    tags = ['hourly']
  )
}}

with final as (

    select
        suggested_response_id,
        conversation_content_id,
        suggested_ai_response,
        feedback,
        is_response_accepted,
        created_at,
        updated_at

    from {{ ref('stg_deel_wiki__suggested_responses') }}

)

select *
from final
