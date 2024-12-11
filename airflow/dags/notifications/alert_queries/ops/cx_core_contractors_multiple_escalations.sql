with dim_organization as (
    select *
    from analytics.core.dim_organization
    where
        total_contracts_ever > 0
        or account_id is not null
        or is_deel_it_enabled
)--select * from dim_organization where organization_id = 20134962337937;
,
processed_tickets as (
    select *
    from analytics.zendesk.zendesk_support_deel__tickets
    where
        created_at >= dateadd(day, -1, current_date())
        and created_at < dateadd(day, 2, dateadd(day, -1, current_date()))
        and all_tags_aggregated like '%support^_ticket%' escape '^'
        and status != 'deleted'
)--select * from processed_tickets;
,
filtered_requesters as (
    select *
    from analytics.zendesk.zendesk_support_deel__users
    where email not like '%@deel.com%' or email is null
    and profile_type like '%contractor%'
)--select * from filtered_requesters where user_id = 20001316042769;
,
latest_ticket as (
    select
        requester_id,
        ticket_linked_organization_id,
        ticket_id as latest_ticket_id,
        created_at as latest_ticket_date,
        count(*) over (partition by requester_id) as ticket_count
    from processed_tickets
)--select * from latest_ticket where latest_ticket_id = 3967976;
,
aggregated_data as (
    select
        '<!subteam^S06DV2XHGTZ> ' as slack_group_user_id,
        requester.name as profile_first_name,
        ifnull(enduser_profile.phone_number, 'not-provided') as phone_number,
        organization.organization_id,
        ifnull(enduser_profile.country,'not-provided') as requester_country,
        latest_ticket.latest_ticket_id,
        latest_ticket.latest_ticket_date,
        latest_ticket.ticket_count
    from latest_ticket
    inner join filtered_requesters requester on latest_ticket.requester_id = requester.user_id
    left join dim_organization organization
        on coalesce(requester.profile_organization_id, latest_ticket.ticket_linked_organization_id) = organization.organization_id
    left join analytics.core.dim_profile enduser_profile
        on requester.email = enduser_profile.email
    where latest_ticket.ticket_count > 5
    qualify row_number() over (partition by latest_ticket.requester_id order by latest_ticket_date desc) = 1
)--select * from aggregated_data;


select
    slack_group_user_id || ', ' || profile_first_name || ' has reached out ' || ticket_count || ' times to support in 2 days. Please reach out and share the ticket link and findings on the thread.

Latest ticket: <a href="https://letsdeel.zendesk.com/agent/tickets/' || latest_ticket_id || '">Click here</a>

Contract Link: <a href="https://admin.deel.network/users/' || organization_id || '/contracts">Click here</a>

Country: ' || requester_country || '

Phone Number: ' || phone_number as message
from aggregated_data
