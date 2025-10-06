-- int_slack_deel__sales_deal_desk_requests.sql

{{
  config(
    materialized = 'table',
    schema = 'ops',
    tags = ['hourly']
  )
}}
--this intermediate layer is used to filter only messages sent through slack channel #sales-deal-desk
with slack_users as (
    select *
    from {{ ref('stg_slack_deel__users') }}
),

resolution_ratings as (
    select *
    from {{ ref('base_slack_deel__deal_desk_requests_resolution_rating') }}
),

final as (
    select

        -- IDs
        m.channel_message_id,
        case
            when position('deel.lightning.force.com' in m.message_analytics ['Opp Link']::string) > 0
                then
                    regexp_substr(m.message_analytics['Opp Link']::string, 'Opportunity/([A-Za-z0-9]+)/view', 1, 1, 'e', 1)
            when position('deel--dealhub.' in message_analytics ['Opp Link']::string) > 0 then
                regexp_substr(m.message_analytics['Opp Link']::string, 'opportunityId=([A-Za-z0-9]+)&isdtp=', 1, 1, 'e', 1)
        end as salesforce_opportunity_id,
        regexp_substr(m.message_analytics['Admin Link'], '/organizations/([0-9]+)/', 1, 1, 'e', 1) as organization_id,

        -- Strings
        m.message_analytics['Requester']::text as requester_name,
        u.profile_email as requester_email,
        m.message_analytics['Manager']::text as requester_manager_name,
        u2.profile_email as manager_email,
        m.message_analytics['Request Type']::text as request_type,
        coalesce(substring(
            m.message_analytics['Request Type']::text,
            charindex('(owned by ', m.message_analytics) + len('(owned by '),
            len(m.message_analytics)
        ), 'Other') as request_type_category,
        m.message_analytics['Region']::text as request_region,
        m.message_analytics['Segment']::text as request_segment,
        m.message_analytics['Opp Link']::text as salesforce_opportunity_link,
        m.message_analytics['Quote Link']::text as dealhub_quote_link,
        m.message_analytics['Admin Link']::text as organization_admin_link,
        m.message_analytics['Request']::text as request_description,
        m.message_analytics['Problem Statement']::text as problem_statement,
        m.message_analytics['Expected Outcome']::text as expected_outcome,
        m.message_analytics['username']::text as username,
        get_path(parse_json(m.message_data), 'reactions[0].name')::text as emoji_reactions,
        r.agent_name as resolution_agent_name,
        r.resolution_rating_submitted_by_email,

        -- Numerics
        r.resolution_rating,

        -- Booleans
        iff(m.message_analytics['SOP Review']::text like '%Yes%', true, false) as was_sop_reviewed,
        iff(
            lower(get_path(parse_json(m.message_data), 'reactions[0].name')::text) in ('x', 'duplicate'),
            true,
            false
        ) as is_duplicate_request,

        -- Timestamps
        r.resolution_rating_submitted_at,
        m.created_at,
        m.updated_at

    from {{ ref('stg_slack_deel__knime_channel_messages') }} as m
        left join slack_users as u
            on m.message_analytics['Requester']::text = u.slack_user_name
        left join slack_users as u2
            on m.message_analytics['Manager']::text = u2.slack_user_name
        left join resolution_ratings as r
            on m.channel_message_id = r.channel_message_id
    where
        m.slack_channel_name = 'sales-deal-desk'
        and is_duplicate_request = false
)

select *
from final
