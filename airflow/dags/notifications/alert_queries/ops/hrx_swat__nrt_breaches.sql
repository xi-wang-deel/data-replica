select
    'https://letsdeel.zendesk.com/agent/tickets/' || tickets.ticket_id as ticket_link,
    tickets.created_at,
    tickets.status,
    tickets.subject,
    assignee.name as assignee_name,
    assignee.assignee_direct_manager_name as assignee_agent_direct_manager_name,
    assignee.slack_user_id
from
     analytics.dbt_zendesk_support.zendesk_support_deel__tickets
     as tickets
left join
     analytics.dbt_zendesk_support.zendesk_support_deel__users
     as assignee on tickets.assignee_id = assignee.user_id
left join
     analytics.dbt_zendesk_support.zendesk_support_deel__groups
     as groups on tickets.group_id = groups.group_id
where
    tickets.is_next_reply_time_last_breach_still_unfulfilled
    and tickets.status not in ('closed', 'solved', 'deleted')
    and tickets.is_next_reply_time_last_breach_still_unfulfilled
    and not tickets.all_tags_aggregated like any('%long_process%')
    and not tickets.is_this_a_long_process
    and groups.name in ('HR Experience', 'HR Experience Leads - NOT SUPPORT', 'Mobility EOR')