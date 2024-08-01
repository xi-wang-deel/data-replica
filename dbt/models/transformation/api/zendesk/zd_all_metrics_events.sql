{{ config(
    materialized = 'incremental',
    transient = false,
    schema = "api_zendesk",
    tags = ["zendesk_metric_events"],
    unique_key = "metric_event_id",
) }}

select
    nullif(id, '')::integer as metric_event_id,
    nullif(ticket_id, '')::integer as ticket_id,
    metric,
    nullif(instance_id, '')::integer as instance_id,
    type as event_type,
    nullif(time, '')::timestamp_tz as event_time,
    nullif(deleted, '')::boolean as deleted,
    nullif(status, '')::variant as status,
    nullif(sla, '')::variant as sla
from
    {{ source('api', 'zd_metric_events') }}
