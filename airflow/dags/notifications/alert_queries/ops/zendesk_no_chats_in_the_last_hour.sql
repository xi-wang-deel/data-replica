with base as (
    select
        created_at,
        ticket_id
    from transformation.stg_zendesk_support.stg_zendesk_support_deel__tickets
    where via_channel in ('native_messaging', 'sunshine_conversations_api', 'chat')
    and date_trunc
    ('hour', created_at) = date_trunc('hour', current_timestamp) - interval '2 hour'
    order by created_at desc
)

select
    iff(count(*) = 0, true, false) as send_if_true
from
base
