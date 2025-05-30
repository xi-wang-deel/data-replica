-- account_user_lead_scoring_events

{{ config(
    schema = 'marketing',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = 'view',
    tags = ['salesforce']
) }}

with final as (
    select
        -- IDs
        unique_key,
        account_user_id,

        -- Strings
        
        event_action,
        event_category,
        event_engagement_level,
        event_label,
        event_products_of_interest,
        marketing_qualified_reason,
        event_lifecycle_status,

        -- Numerics
        event_score,

        -- Timestamps
        event_at
    from {{ ref('int_lead_scoring_events') }}
)

select * from final
