{{
  config(
    materialized = 'table',
    schema = 'machine_learning',
    tags = ['ml']
  )
}}

select
    t.ticket_id,
    m.organization_id,
    t.created_at,
    s.ticket_sentiment
from
    {{ ref('zd_tickets_org_mapping') }} as m
    left join {{ ref('zendesk_support_deel__tickets') }} as t
        on t.ticket_id = m.ticket_id
    left join {{ ref('zendesk_support_deel__groups') }} as g
        on t.group_id = g.group_id
    left join {{ ref('stg_machine_learning_analytics_deel__zd_sentiment') }} as s
        on t.ticket_id = s.ticket_id
where
    t.status != 'deleted'
    and (t.via_channel != 'side_conversation' or t.via_channel is null)
    and (t.form_name != 'Support Internal requests' or t.form_name is null)
    and (t.first_group_ever in ('Support L1', 'Norah') or g.name in ('Support L1', 'Norah'))
    and t.last_chat_load_root_cause is not null
    and t.last_chat_load_root_cause not like '%other%'
    and m.organization_id is not null
