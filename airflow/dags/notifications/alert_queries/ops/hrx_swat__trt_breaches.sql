with base as (
    select
        'https://letsdeel.zendesk.com/agent/tickets/' || tickets.ticket_id as ticket_link,
        groups.name as group_name,
        assignee.name as assignee_name,
        tickets.status,
        tickets.created_at,
        tickets.employee_country,
        tickets.subject,
        tickets.first_reply_time_breached_at,
        tickets.is_first_reply_time_last_breach_still_unfulfilled,
        '<@' || assignee.slack_user_id || '> ' as slack_user_id,
        '<@' || manager.slack_user_id || '> ' as manager_slack_user_id
    from
         analytics.zendesk.zendesk_support_deel__tickets as tickets

    left join analytics.zendesk.zendesk_support_deel__users as assignee
        on tickets.assignee_id = assignee.user_id

    left join analytics.zendesk.zendesk_support_deel__tickets_history_fact as tickets_history_fact
        on tickets_history_fact.ticket_id = tickets.ticket_id

    left join analytics.zendesk.zendesk_support_deel__groups as groups
        on tickets.group_id = groups.group_id

    left join transformation.core.int_deel_employees as manager
        on assignee.assignee_direct_manager_email = manager.deel_work_email

    where
        tickets.status not in ('closed', 'solved', 'deleted')
    --     and not tickets.subject like any('%Employee Onboarding:%', '%Contract end request%', '%Approval process mutual termination%')
        and tickets.inbound_or_outbound = 'inbound'
        and not tickets.all_tags_aggregated like '%eor_onboarding_2.0%'
        and not tickets.is_this_a_long_process = true
        and (case
                when tickets.status in ('open', 'new') and tickets_history_fact.first_response is null then tickets.time_from_created_to_now_business_hours > 24
                when tickets.status in ('open', 'new') and tickets_history_fact.first_response is not null and coalesce(tickets_history_fact.first_solved,tickets_history_fact.first_closed) is null then tickets.time_from_created_to_now_business_hours > 48
                when tickets.status in ('open', 'new') and tickets_history_fact.first_response is not null and (coalesce(tickets_history_fact.first_solved,tickets_history_fact.first_closed)) is not null then tickets.time_from_created_to_now_business_hours > 120
            end)
        and groups.name in ('HR Experience', 'HR Experience Leads - NOT SUPPORT', 'Mobility EOR', 'Mobility Standalone', 'PEO HRX')
)

select 'Hi ' || coalesce(slack_user_id, '') || ',
    cc. ' || coalesce(manager_slack_user_id, '') || '
     Heads up for this user regarding the following:
     - Heads up Type: Zendesk breach
     - Breach Description: TRT Breach/Aged ticket - Please close or create an outbound and merge
     - Ticket status: ' || coalesce(status, '') || '
     - Link to the case: ' || coalesce(ticket_link, '') || '
     Details:
     - Ticket created: ' || coalesce(to_char(created_at, 'YYYY-MM-DD HH24:MI:SS'), '') || '
     - Employee country: ' || coalesce(employee_country, '') || '
     - Ticket subject: ' || coalesce(subject, '')
    as message
from base