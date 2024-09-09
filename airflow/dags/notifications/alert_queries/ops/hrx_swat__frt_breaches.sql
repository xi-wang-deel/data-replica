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
    tickets.status not in ('closed', 'solved', 'deleted')
    and tickets.number_of_hrx_public_comments = 0
    and not tickets.all_tags_aggregated like any('%auto_comms_termination_client%', '%document_dropoff%', '%long_conversation%', '%outbound_mobility%', '%eor_onboarding_2.0%', '%inbound_mobility%')
    and tickets.tags_frt_is_breached = true
    and groups.name in ('Airswift Mobility', 'Binance Mobility - NOT SUPPORT', 'HR Experience', 'HR Experience Leads - NOT SUPPORT', 'Mobility EOR', 'Mobility Standalone')
