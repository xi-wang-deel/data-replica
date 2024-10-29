-- int_slack_deel__mobility_discount_requests.sql

{{
  config(
    materialized = 'view',
    schema = 'ops',
    tags = ['hourly']
  )
}}
--this intermediate layer is used to filter only messages sent through slack channel #mobility-discount-request
with slack_users as (
    select *
    from {{ ref('stg_slack_deel__users') }}
),

final as (
    select

        -- IDs
        m.channel_message_id,
        case
            when position('deel.lightning.force.com' in m.message_analytics ['SFDC opportunity link:']::string) > 0
                then
                    regexp_substr(m.message_analytics['SFDC opportunity link:']::string, 'Opportunity/([A-Za-z0-9]+)/view', 1, 1, 'e', 1)
            when position('deel--dealhub.' in m.message_analytics ['SFDC opportunity link:']::string) > 0 then
                regexp_substr(m.message_analytics['SFDC opportunity link:']::string, 'opportunityId=([A-Za-z0-9]+)&isdtp=', 1, 1, 'e', 1)
        end as salesforce_opportunity_id,


        -- Strings
        m.message_analytics['Requested by:']::text as requester_name,
        u.profile_email as requester_email,
        m.message_analytics['Requester''s Manager:']::text as requester_manager_name,
        u2.profile_email as manager_email,
        m.message_analytics['Visa Country:']::text as visa_country,
        m.message_analytics['Client:']::text as client_name,
        m.message_analytics['Product/Visa:']::text as visa_product,
        m.message_analytics['Discount Reason:']::text as discount_reason,
        m.message_analytics['Links']::text as related_links,
        m.message_analytics['SFDC opportunity link:']::text as sfdc_opportunity_link,
        get_path(parse_json(m.message_data), 'reactions[0].name')::text as emoji_reactions,

        -- Numerics
        try_cast(regexp_replace(m.message_analytics['# of EORs Requested:']::text, '[^0-9.-]', '') as number) as eors_requested,
        try_cast(regexp_replace(m.message_analytics['Blanket Discount %:']::text, '[^0-9.-]', '') as number) as blanket_discount_percentage,
        try_cast(regexp_replace(m.message_analytics['One-time Discount %:']::text, '[^0-9.-]', '') as number) as one_time_discount_percentage,
        try_cast(regexp_replace(m.message_analytics['Visa Management Fee Discount $:']::text, '[^0-9.-]', '') as number)
            as visa_management_fee_discount,

        -- Booleans


        -- Dates

        -- Timestamps
        m.created_at,
        m.updated_at

        -- JSON

    from {{ ref('stg_slack_deel__knime_channel_messages') }} as m
        left join slack_users as u
            on m.message_analytics['Requested by:']::text = u.slack_user_name
        left join slack_users as u2
            on m.message_analytics['Requester''s Manager:']::text = u2.slack_user_name
    where m.slack_channel_name = 'mobility-discount-request'
)

select *
from final
