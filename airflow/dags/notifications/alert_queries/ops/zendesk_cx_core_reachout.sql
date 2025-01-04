with dim_organization as (
    select *
    from analytics.core.dim_organization
    where
        total_contracts_ever > 0
        or account_id is not null
        or is_deel_it_enabled
),

zendesk_tickets as (
    select *
    from analytics.zendesk.zendesk_support_deel__tickets
),

latest_timestamp as (
    select max(created_at) as latest_created_at
    from zendesk_tickets
),

base_filtered_tickets as (
    select
        t.ticket_id,
        t.requester_id,
        t.created_at,
        t.status,
        t.all_tags_aggregated,
        t.group_id,
        t.ticket_linked_organization_id
    from zendesk_tickets as t
        left join analytics.zendesk.zendesk_support_deel__groups as g
            on t.group_id = g.group_id
    where
        t.all_tags_aggregated like '%support^_ticket%' escape '^'
        and not (
            t.all_tags_aggregated like '%peo^_domain%' escape '^'
            or t.all_tags_aggregated like '%assigned^_to^_credit^_control%' escape '^'
            or t.all_tags_aggregated like '%country^_pod%' escape '^'
            or t.all_tags_aggregated like '%instant^_calcom^_call%' escape '^'
        )
        and t.status != 'deleted'
        and (
            g.name not like '%Client Pod%'
            and g.name not like '%Client Senior%'
            or g.name is null
        )
),

processed_tickets as (
    select b.*
    from base_filtered_tickets as b
        cross join latest_timestamp as lt
    where
        b.created_at >= dateadd(hour, -2, lt.latest_created_at)
        and b.created_at <= lt.latest_created_at
),

filtered_requesters as (
    select *
    from analytics.zendesk.zendesk_support_deel__users
    where
        email not like '%@deel.com%' or email is null
        and profile_type like '%contractor%'
),

tickets_last_7d as (
    select b.*
    from base_filtered_tickets as b
        cross join latest_timestamp as lt
    where
        b.created_at between dateadd(day, -7, lt.latest_created_at)
        and dateadd(hour, -2, lt.latest_created_at)
),

already_triggered_7d as (
    select distinct requester_id
    from (
        select
            requester_id,
            created_at,
            /* earliest_of_3 = the min timestamp among the 3-row window */
            min(created_at) over (
                partition by requester_id
                order by created_at
                rows between 2 preceding and current row
            ) as earliest_of_3,
            /* how many tickets in this 3-row window */
            count(*) over (
                partition by requester_id
                order by created_at
                rows between 2 preceding and current row
            ) as cnt_in_3_window
        from tickets_last_7d
    ) as sub
    where
        cnt_in_3_window >= 3
        and datediff('hour', earliest_of_3, created_at) <= 2
),

latest_ticket as (
    select
        requester_id,
        ticket_linked_organization_id,
        ticket_id as latest_ticket_id,
        created_at as latest_ticket_date,
        count(*) over (partition by requester_id) as ticket_count
    from processed_tickets
),

aggregated_data as (
    select
        '<!subteam^S07P0P56LHZ> ' as slack_group_user_id,
        latest_ticket.requester_id,
        requester.name as profile_first_name,
        coalesce(enduser_profile.phone_number, 'not-provided') as phone_number,
        coalesce(enduser_profile.email, 'not-provided') as email,
        organization.organization_id,
        coalesce(enduser_profile.country, 'not-provided') as requester_country,
        latest_ticket.latest_ticket_id,
        latest_ticket.latest_ticket_date,
        coalesce(
            'https://letsdeel.zendesk.com/agent/tickets/' || latest_ticket.latest_ticket_id,
            'not-provided'
        ) as latest_ticket_link,
        'https://admin.deel.network/users/' || organization.organization_id || '/contracts' as contract_link,
        latest_ticket.ticket_count
    from latest_ticket
        inner join filtered_requesters as requester
            on latest_ticket.requester_id = requester.user_id
        left join dim_organization as organization
            on coalesce(
                requester.profile_organization_id,
                latest_ticket.ticket_linked_organization_id
            ) = organization.organization_id
        left join analytics.core.dim_profile as enduser_profile
            on requester.email = enduser_profile.email
        left join already_triggered_7d
            on latest_ticket.requester_id = already_triggered_7d.requester_id
    where
        latest_ticket.ticket_count > 2
        and organization.organization_id is not null
        and already_triggered_7d.requester_id is null

    qualify row_number() over (
        partition by latest_ticket.requester_id
        order by latest_ticket.latest_ticket_date desc
    ) = 1
)


select
    ':bell: *Support Alert: ' || profile_first_name || '* :bell:\n'
    || slack_group_user_id || '\n\n'
    || '>*Ticket Count:* ' || profile_first_name || ' has reached out *' || ticket_count
    || ' times* to support in the last 2 hours. Please review and respond.\n'
    || '>*Latest Ticket:* ' || latest_ticket_link || '\n'
    || '>*Contract Link:* ' || contract_link || '\n'
    || '>*Country:* ' || requester_country || '\n'
    || '>*Phone Number:* ' || phone_number || '\n'
    || '>*Email:* ' || email as message
from aggregated_data
