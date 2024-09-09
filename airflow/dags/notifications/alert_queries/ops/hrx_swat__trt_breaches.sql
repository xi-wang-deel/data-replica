SELECT
    'https://letsdeel.zendesk.com/agent/tickets/' || tickets.ticket_id as ticket_link,
    groups.name as group_name,
    assignee.name as assignee_name,
    tickets.created_at,
    tickets.employee_country,
    tickets.subject,
    tickets.first_reply_time_breached_at,
    tickets.is_first_reply_time_last_breach_still_unfulfilled,
    assignee.slack_user_id
from
     analytics.dbt_zendesk_support.zendesk_support_deel__tickets
     as tickets
left join
     analytics.dbt_zendesk_support.zendesk_support_deel__users
     as assignee on tickets.assignee_id = assignee.user_id
left join
     analytics.dbt_zendesk_support.zendesk_support_deel__tickets_history_fact
     as tickets_history_fact on tickets_history_fact.ticket_id = tickets.ticket_id
left join
     analytics.dbt_zendesk_support.zendesk_support_deel__groups
     as groups on tickets.group_id = groups.group_id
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