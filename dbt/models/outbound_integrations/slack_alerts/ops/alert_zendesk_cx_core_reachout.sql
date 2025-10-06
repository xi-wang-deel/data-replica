--alert_zendesk_cx_core_reachout.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts']
) }}

with dim_organization as (
    select *
    from {{ ref('dim_organization') }}
    where
        total_contracts_ever > 0
        or account_id is not null
        or is_deel_it_enabled
),

sent_results as (
    select zendesk_ticket_id
    from {{ ref('base_zendesk_ops_slack_alerts_log') }}
    where
        ops_alert_type = 'cx_core_reachout'
        and created_at > dateadd('day', -1, current_timestamp())
),

zendesk_tickets as (
    select
        t.ticket_id,
        t.requester_id,
        t.created_at,
        t.status,
        t.all_tags_aggregated,
        t.group_id,
        t.ticket_linked_organization_id,
        -- Flag the ticket as directly alerted if it matches in sent_results
        sr.zendesk_ticket_id is not null as originally_alerted,
        -- Compute the earliest alerted ticket timestamp per requester (if any)
        min(case when sr.zendesk_ticket_id is not null then t.created_at end)
            over (partition by t.requester_id) as first_alert_time,
        -- Mark a ticket as already alerted if it either is directly alerted
        -- or its created_at is before the first alerted ticket for the requester.
        (
            sr.zendesk_ticket_id is not null
            or (
                min(case when sr.zendesk_ticket_id is not null then t.created_at end)
                    over (partition by t.requester_id)
                is not null
                and t.created_at < min(case when sr.zendesk_ticket_id is not null then t.created_at end)
                    over (partition by t.requester_id)
            )
        ) as was_already_alerted
    from {{ ref('zendesk_support_deel__tickets') }} as t
        left join {{ ref('zendesk_support_deel__groups') }} as g
            on t.group_id = g.group_id
        left join sent_results as sr
            on t.ticket_id = sr.zendesk_ticket_id
    where
        t.all_tags_aggregated like '%support^_ticket%' escape '^'
        and not (
            t.all_tags_aggregated like '%peo^_domain%' escape '^'
            or t.all_tags_aggregated like '%assigned^_to^_credit^_control%' escape '^'
            or t.all_tags_aggregated like '%country^_pod%' escape '^'
        )
        and t.status != 'deleted'
        and (
            g.name not like '%Client Pod%'
            and g.name not like '%Client Senior%'
            or g.name is null
        )
        and t.created_at >= dateadd('day', -2, current_timestamp())
),

processed_tickets as (
    select *
    from zendesk_tickets
),

-- Capture, per requester, the most recent ticket that already triggered an alert.
last_alerted_ticket as (
    select
        requester_id,
        max(created_at) as last_alert_time
    from zendesk_tickets
    where originally_alerted = true
    group by requester_id
),

filtered_requesters as (
    select *
    from {{ ref('zendesk_support_deel__users') }}
    where
        (email not like '%@deel.com%' or email is null)
        and profile_type like '%contractor%'
),

-- Pick the latest non-alerted ticket per requester that is at least 24 hours after their last alert (if any).
latest_candidate_ticket as (
    select
        pt.requester_id,
        pt.ticket_linked_organization_id,
        pt.ticket_id as latest_ticket_id,
        pt.created_at as latest_ticket_date
    from processed_tickets as pt
        left join last_alerted_ticket as lat
            on pt.requester_id = lat.requester_id
    where
        pt.was_already_alerted = false
        and (
            lat.last_alert_time is null
            or dateadd('hour', 24, lat.last_alert_time) <= pt.created_at
        )
    qualify row_number() over (
        partition by pt.requester_id
        order by pt.created_at desc
    ) = 1
),

-- Count non-alerted tickets within a 2-hour window ending at the candidate ticket's timestamp.
ticket_counts as (
    select
        pt.requester_id,
        count(*) as ticket_count
    from processed_tickets as pt
        inner join latest_candidate_ticket as lct
            on
                pt.requester_id = lct.requester_id
                and pt.created_at between dateadd('hour', -2, lct.latest_ticket_date) and lct.latest_ticket_date
                and pt.was_already_alerted = false
    group by pt.requester_id
),

aggregated_data as (
    select
        '<!subteam^S07P0P56LHZ> ' as slack_group_user_id,
        lct.requester_id,
        requester.name as profile_first_name,
        coalesce(enduser_profile.phone_number, 'not-provided') as phone_number,
        coalesce(enduser_profile.email, 'not-provided') as email,
        organization.organization_id,
        coalesce(enduser_profile.country, 'not-provided') as requester_country,
        lct.latest_ticket_id,
        lct.latest_ticket_date,
        coalesce(
            'https://letsdeel.zendesk.com/agent/tickets/' || lct.latest_ticket_id,
            'not-provided'
        ) as latest_ticket_link,
        'https://admin.deel.network/users/' || organization.organization_id || '/contracts' as contract_link,
        tc.ticket_count
    from latest_candidate_ticket as lct
        inner join filtered_requesters as requester
            on lct.requester_id = requester.user_id
        left join dim_organization as organization
            on coalesce(
                requester.profile_organization_id,
                lct.ticket_linked_organization_id
            ) = organization.organization_id
        left join {{ ref('dim_profile') }} as enduser_profile
            on
                requester.email = enduser_profile.email
                and enduser_profile.profile_type = 'client'
        inner join ticket_counts as tc
            on lct.requester_id = tc.requester_id
    where
        tc.ticket_count > 2
        and organization.organization_id is not null
)

select
    ':bell: *Support Alert: ' || profile_first_name || '* :bell:\n'
    || slack_group_user_id || '\n\n'
    || '>*Ticket Count:* ' || profile_first_name || ' has reached out *' || ticket_count
    || ' times* to support in the last 2 hours. Please review and respond.\n'
    || '>*Latest Ticket:* <' || latest_ticket_link || '|#' || latest_ticket_id || '> \n'
    || '>*Contract Link:* <' || contract_link || '|#' || organization_id || '> \n'
    || '>*Country:* ' || requester_country || '\n'
    || '>*Phone Number:* ' || phone_number || '\n'
    || '>*Email:* ' || email as slack_message,
    latest_ticket_id as ticket_id,
    'cx_core_reachout' as ops_alert_type,
    'zendesk' as ops_platform
from aggregated_data
