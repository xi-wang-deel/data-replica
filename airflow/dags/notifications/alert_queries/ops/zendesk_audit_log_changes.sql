select
    created_at,
    actor_name,
    source_type,
    action_label,
    source_label,
    change_description
from
    RAW.API.ZD_TICKET_AUDIT_LOGS
where source_type in (
'automation',
'group',
'macro',
'rule',
'sla/policy',
'trigger'
)
    and date_trunc('day', created_at) = current_date()-1
order by created_at asc