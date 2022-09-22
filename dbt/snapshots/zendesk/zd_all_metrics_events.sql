{% snapshot zd_all_metrics_events_snapshot %}

{{ config(
    tags = ['zendesk_metric_events'],
    target_schema = 'DBT_zendesk',
    strategy = 'check',
    check_cols = 'all',
    unique_key = "metric_event_id"
) }}

select
    nullif(id,'')::integer as metric_event_id,
    nullif(ticket_id,'')::integer as ticket_id,
    metric,
    nullif(instance_id,'')::integer as instance_id,
    type as event_type,
    nullif(time,'')::timestamp_tz as event_time,
    nullif(deleted,'')::boolean as deleted,
    nullif(status,'') as status,
    nullif(sla,'') as sla
from
    {{ source('api', 'zd_metric_events') }}

{% endsnapshot %}