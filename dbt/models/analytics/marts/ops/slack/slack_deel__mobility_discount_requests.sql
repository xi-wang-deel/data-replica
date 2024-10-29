-- slack_deel__mobility_discount_requests.sql

{{
  config(
    materialized = 'table',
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


        -- Strings
        requester_name,
        requester_email,
        requester_manager_name,
        manager_email,
        visa_country,
        client_name,
        visa_product,
        discount_reason,
        sfdc_opportunity_link,
        emoji_reactions,

        -- Numerics
        eors_requested,
        blanket_discount_percentage,
        one_time_discount_percentage,
        visa_management_fee_discount,

        -- Booleans


        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- JSON

    from {{ ref('int_slack_deel__mobility_discount_requests') }}
)

select *
from final
