with dim_organization as (
    select *
    from analytics.core.dim_organization
    where
        total_contracts_ever > 0
        or account_id is not null
        or is_deel_it_enabled
),
zendesk_tickets as (
    select t.*
    from analytics.zendesk.zendesk_support_deel__tickets t
),

latest_timestamp as (
    select max(created_at) as latest_created_at
    from zendesk_tickets
),

processed_tickets as (
    select t.*
    from zendesk_tickets t
    left join analytics.zendesk.zendesk_support_deel__groups g
        on t.group_id = g.group_id
    cross join latest_timestamp lt
    where
         t.created_at >= dateadd(hour, -2, lt.latest_created_at)
        and t.created_at <= lt.latest_created_at
        and t.all_tags_aggregated like '%support^_ticket%' escape '^'
        and not (
            t.all_tags_aggregated like '%peo^_domain%' escape '^'
         or t.all_tags_aggregated like '%assigned^_to^_credit^_control%' escape '^'
         or t.all_tags_aggregated like '%country^_pod%' escape '^'
        )
        and t.status != 'deleted'
        and (g.name not like '%Client Pod%' and g.name not like '%Client Senior%' or g.name is null)
),

filtered_requesters as (
    select *
    from analytics.zendesk.zendesk_support_deel__users
    where email not like '%@deel.com%' or email is null
    and profile_type like '%contractor%'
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
        requester.name as profile_first_name,
        ifnull(enduser_profile.phone_number, 'not-provided') as phone_number,
        ifnull(enduser_profile.email, 'not-provided') as email,
        organization.organization_id,
        ifnull(enduser_profile.country,'not-provided') as requester_country,
        latest_ticket.latest_ticket_id,
        latest_ticket.latest_ticket_date,
                coalesce(
            'https://letsdeel.zendesk.com/agent/tickets/' || latest_ticket.latest_ticket_id,
            'not-provided'
        ) as latest_ticket_link,
        coalesce(
            'https://admin.deel.network/users/' || organization.organization_id || '/contracts',
            'not-provided'
        ) as contract_link,
        latest_ticket.ticket_count
    from latest_ticket
    inner join filtered_requesters requester on latest_ticket.requester_id = requester.user_id
    left join dim_organization organization
        on coalesce(requester.profile_organization_id, latest_ticket.ticket_linked_organization_id) = organization.organization_id
    left join analytics.core.dim_profile enduser_profile
        on requester.email = enduser_profile.email
    where latest_ticket.ticket_count > 2
    qualify row_number() over (partition by latest_ticket.requester_id order by latest_ticket_date desc) = 1
)

select
    ':bell: *Support Alert: ' || profile_first_name || '* :bell:\n' ||
    slack_group_user_id || '\n\n' ||
    '>*Ticket Count:* ' || profile_first_name || ' has reached out *' || ticket_count || ' times* to support in the last 2 hours. Please review and respond.\n' ||
    '>*Latest Ticket:* ' || latest_ticket_link || '\n' ||
    '>*Contract Link:* ' || contract_link || '\n' ||
    '>*Country:* ' || requester_country || '\n' ||
    '>*Phone Number:* ' || phone_number || '\n' ||
    '>*Email:* ' || email as message
from aggregated_data
