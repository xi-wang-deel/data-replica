-- slack_deel__sales_deal_desk_requests.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'ops',
    tags = ['hourly']
  )
}}

with final as (
    select

        -- IDs
        channel_message_id,
        salesforce_opportunity_id,
        organization_id,


        -- Strings
        requester_name,
        requester_email,
        requester_manager_name,
        manager_email,
        request_type,
        request_type_category,
        request_region,
        request_segment,
        salesforce_opportunity_link,
        dealhub_quote_link,
        organization_admin_link,
        request_description,
        problem_statement,
        expected_outcome,
        emoji_reactions,
        resolution_agent_name,
        resolution_rating_submitted_by_email,

        -- Numerics
        resolution_rating,

        -- Booleans
        was_sop_reviewed,

        -- Dates

        -- Timestamps
        resolution_rating_submitted_at,
        created_at,
        updated_at

        -- JSON

    from {{ ref('int_slack_deel__sales_deal_desk_requests') }}
)

select *
from final
