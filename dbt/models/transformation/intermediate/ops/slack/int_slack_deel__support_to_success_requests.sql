-- int_slack_deel__support_to_success_requests.sql

{{
  config(
    materialized = 'view',
    schema = 'ops',
    tags = ['hourly']
  )
}}
--this intermediate layer is used to filter only messages sent through slack channel #support-to-success
with final as (
    select

        -- IDs
        channel_message_id,

        -- Strings
        message_analytics['Requester:']::text as requester,
        message_analytics['Request Type:']::text as request_type,
        message_analytics['Client Profile Link:']::text as client_profile_link,
        message_analytics['Client Organization Link:']::text as client_organization_link,
        message_analytics['Employee/IC Profile Link:']::text as employee_ic_profile_link,
        message_analytics['Zendesk Link:']::text as zendesk_link,
        message_analytics['Customer Success Owner/Manager:']::text as customer_success_owner_manager,
        message_analytics['Account Owner:']::text as account_owner,
        message_analytics['Details of Pending Info or Issue:']::text as details_of_pending_info_or_issue,
        message_analytics['Requested Next Steps:']::text as requested_next_steps,
        message_analytics['username']::text as username,
        get_path(parse_json(message_data), 'reactions[0].name')::text as emoji_reactions,

        -- Numerics


        -- Booleans


        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- JSON

    from {{ ref('stg_slack_deel__knime_channel_messages') }}
    where slack_channel_id = 'C07S1CH0EE8'
)

select *
from final
