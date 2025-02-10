with base as (
    select
        'https://letsdeel.zendesk.com/agent/tickets/' || tickets.ticket_id as ticket_link,
        tickets.created_at,
        tickets.status,
        tickets.subject,
        assignee.name as assignee_name,
        assignee.assignee_direct_manager_name as assignee_agent_direct_manager_name,
        '<@' || assignee.slack_user_id || '> ' as slack_user_id,
        '<@' || manager.slack_user_id || '> ' as manager_slack_user_id
    from
        analytics.zendesk.zendesk_support_deel__tickets as tickets

    left join analytics.zendesk.zendesk_support_deel__users as assignee
        on tickets.assignee_id = assignee.user_id

    left join analytics.zendesk.zendesk_support_deel__groups as groups
        on tickets.group_id = groups.group_id

    left join transformation.core.int_deel_employees as manager
        on assignee.assignee_direct_manager_email = manager.deel_work_email
    where
        tickets.status not in ('closed', 'solved', 'deleted')
        and tickets.number_of_hrx_public_comments = 0
        and not tickets.all_tags_aggregated like any('%auto_comms_termination_client%', '%document_dropoff%', '%long_conversation%', '%outbound_mobility%', '%eor_onboarding_2.0%', '%inbound_mobility%')
        and tickets.was_first_reply_time_sla_breached = true
        and groups.name in ('Airswift Mobility', 'Binance Mobility - NOT SUPPORT', 'HR Experience', 'HR Experience Leads - NOT SUPPORT', 'Mobility EOR', 'Mobility Standalone')
)

select 'Hi ' || coalesce(slack_user_id, '') || ',
    cc. ' || coalesce(manager_slack_user_id, '') || '
     Heads up for this user regarding the following:
     - Heads up Type: Zendesk breach
     - Breach Description: FRT Breach - Please action
     - Ticket status: ' || coalesce(status, '') || '
     - Link to the case: ' || coalesce(ticket_link, '') || '
     Details:
     - Ticket created: ' || coalesce(to_char(created_at, 'YYYY-MM-DD HH24:MI:SS'), '') || '
     - Ticket subject: ' || coalesce(subject, '')
    as message
from base
