-- int_deel_mobility__application_status_timestamps.sql

{{
  config(
    materialized = 'table',
    schema = 'mobility',
    enabled = false,
    tags = ['hourly']
  )
}}

-- possible application statuses
{% set status_values = dbt_utils.get_column_values(
        table=ref('stg_deel_mobility__event_log'),
        column='details:status::string',
        default=['None']
) %}

with events as (
    select
        event_log.event_id,
        event_log.process_id as ticket_id,
        event_log.details['status']::string as status,
        event_log.created_at
    from
        {{ ref('stg_deel_mobility__event_log') }} as event_log
        left join {{ ref('stg_deel_mobility__applications') }} as applications
            on event_log.process_id = applications.visa_application_id
    where event_log.type = 'STATUS'
),

final as (
    select
        ticket_id,
        {% for status in status_values %}
            min(case when status = '{{ status }}' then created_at end) as {{ status | lower }}_first_timestamp,
            max(case when status = '{{ status }}' then created_at end) as {{ status | lower }}_last_timestamp{% if not loop.last %},{% endif %}
        {% endfor %}
    from events
    group by 1
)

select *
from final
