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
    from analytics.zendesk.zendesk_support_deel__tickets as t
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
    select
        slack_user_id,
        profile_email
    from transformation.stg_slack_deel.stg_slack_deel__users
),

comments_alert as (
    select
        ticket_id,
        min(created) as min_comment_alerted_at

    from transformation.ops.int_zendesk_support_deel__tickets_base_conversation
    where
        role = 'agent'
        and (
            body like '%language is not acceptable%'
            or body like '%calm and respectful manner%'
        )
    group by 1
),

tag_alerts as (
    select
        ticket_id,
        min(updated) as min_tag_alerted_at

    from transformation.stg_zendesk_support.stg_zendesk_support_deel__tickets_tag_history
    where
        tag = 'abusive_customer'
        and is_still_tagged = true
    group by 1
),

tags_comments_alerts as (
    select
        coalesce(ca.ticket_id, ta.ticket_id) as ticket_id,
        coalesce(ta.min_tag_alerted_at, '9999-12-31 23:59:00.000 +0000') as tag_alert_at,
        coalesce(ca.min_comment_alerted_at, '9999-12-31 23:59:00.000 +0000') as comment_alert_at,
        least(tag_alert_at, comment_alert_at) as min_alert_at

    from comments_alert as ca
        full outer join tag_alerts as ta
            on ca.ticket_id = ta.ticket_id
),

processed_tickets as (
    select tickets.*
    from zendesk_tickets as tickets
        left join tags_comments_alerts as tca
            on tickets.ticket_id = tca.ticket_id
    where
        tickets.status != 'deleted'
        and (
            tickets.agent_comments_list like '%language is not acceptable%'
            or tickets.agent_comments_list like '%calm and respectful manner%'
            or tickets.all_tags_aggregated like '%abusive^_customer%' escape '^'
        )
        and tca.min_alert_at >= dateadd(hour, -2, current_timestamp())
        and tca.min_alert_at <= current_timestamp()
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
        inner join requester_users as requester
            on latest_ticket.requester_id = requester.user_id
        left join dim_organization as organization
            on coalesce(requester.profile_organization_id, latest_ticket.ticket_linked_organization_id) = organization.organization_id
        left join analytics.core.dim_profile as enduser_profile
            on requester.email = enduser_profile.email
        left join assignee_users as assignee
            on latest_ticket.assignee_id = assignee.user_id
        left join slack_users as su_assignee_manager
            on assignee.assignee_direct_manager_email = su_assignee_manager.profile_email
        left join slack_users as su_requester_csm
            on organization.csm_email = su_requester_csm.profile_email
        left join slack_users as su_org_acct_owner
            on organization.account_owner_email = su_org_acct_owner.profile_email

    qualify row_number() over (partition by latest_ticket.requester_id order by latest_ticket.latest_ticket_date desc) = 1
)

select
    '<@' || organization_csm_slack_user_id || '>, <@'
    || organization_acct_owner_slack_user_id || '>, '
    || profile_first_name || ' from *'
    || organization_company_name
    || '* has been flagged for *abusive language* to our support teams.' || '\n'
    || 'Please *review and reach out* to your client POC if you find it appropriate.\n\n'

    || '>*Flagged ticket:* ' || latest_ticket_link || '\n'
    || '>*Contract Link:* ' || contract_link || '\n'
    || '>*Worker Type:* ' || requester_profile_type || '\n'
    || '>*Abusive Worker Email:* ' || requester_email || '\n'
    || 'CC: ' || slack_user_id || ', <@' || assignee_manager_slack_user_id || '>' as message
from aggregated_data

