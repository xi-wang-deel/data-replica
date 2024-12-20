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

assignee_users as (
    select *
    from analytics.zendesk.zendesk_support_deel__users
),

requester_users as (
    select *
    from analytics.zendesk.zendesk_support_deel__users
),

slack_users as ( -- retrieves Slack user information for linking with Jira issues
    select slack_user_id,
           profile_email
    from transformation.stg_slack_deel.stg_slack_deel__users
),

latest_timestamp as (
    select max(updated_at) as latest_updated_at
    from zendesk_tickets
),

processed_tickets as (
    select *
    from zendesk_tickets as tickets
    cross join latest_timestamp lt
    where
        tickets.status != 'deleted'
        and (
            tickets.agent_comments_list like '%language is not acceptable%'
            or tickets.agent_comments_list like '%calm and respectful manner%'
            or tickets.all_tags_aggregated like '%abusive^_customer%' escape '^'
        )
        and tickets.updated_at >= dateadd(hour, -2, lt.latest_updated_at)
        and tickets.updated_at <= lt.latest_updated_at
),

latest_ticket as (
    select
        assignee_id,
        requester_id,
        ticket_linked_organization_id,
        ticket_id as latest_ticket_id,
        created_at as latest_ticket_date,
        count(*) over (partition by requester_id) as ticket_count
    from processed_tickets
),

aggregated_data as (
    select
        '<@U02JQATJ5TM>' as slack_user_id,
        requester.name as profile_first_name,
        coalesce(organization.name, 'not-provided') as organization_company_name,
        coalesce(su_requester_csm.slack_user_id, 'not-provided') as organization_csm_slack_user_id,
        coalesce(su_org_acct_owner.slack_user_id, 'not-provided') as organization_acct_owner_slack_user_id,
        su_assignee_manager.slack_user_id as assignee_manager_slack_user_id,
        requester.profile_type as requester_profile_type,
        requester.email as requester_email,
        coalesce(
            'https://letsdeel.zendesk.com/agent/tickets/' || latest_ticket.latest_ticket_id,
            'not-provided'
        ) as latest_ticket_link,
        coalesce(
            'https://admin.deel.network/users/' || organization.organization_id || '/contracts',
            'not-provided'
        ) as contract_link

    from latest_ticket
    inner join requester_users requester
        on latest_ticket.requester_id = requester.user_id
    left join dim_organization organization
        on coalesce(requester.profile_organization_id, latest_ticket.ticket_linked_organization_id) = organization.organization_id
    left join analytics.core.dim_profile enduser_profile
        on requester.email = enduser_profile.email
    left join assignee_users assignee
        on latest_ticket.assignee_id = assignee.user_id
    left join slack_users su_assignee_manager
        on su_assignee_manager.profile_email = assignee.assignee_direct_manager_email
    left join slack_users su_requester_csm
        on su_requester_csm.profile_email = organization.csm_email
    left join slack_users su_org_acct_owner
        on su_org_acct_owner.profile_email = organization.account_owner_email

    qualify row_number() over (partition by latest_ticket.requester_id order by latest_ticket_date desc) = 1
)
--select * from aggregated_data;

select
    '<@' || organization_csm_slack_user_id || '>, <@' ||
    organization_acct_owner_slack_user_id || '>, ' ||
    profile_first_name || ' from *' ||
    organization_company_name ||
    '* has been flagged for *abusive language* to our support teams.' || '\n' ||
    'Please *review and reach out* to your client POC if you find it appropriate.\n\n' ||

    '>*Flagged ticket:* ' || latest_ticket_link || '\n' ||
    '>*Contract Link:* ' || contract_link || '\n' ||
    '>*Worker Type:* ' || requester_profile_type || '\n' ||
    '>*Abusive Worker Email:* ' || requester_email || '\n' ||
    'CC: '|| slack_user_id || ', <@' || assignee_manager_slack_user_id ||'>' as message
from aggregated_data
