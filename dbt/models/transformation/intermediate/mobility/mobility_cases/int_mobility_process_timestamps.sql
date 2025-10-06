-- int_mobility_process_timestamps

{{
  config(
    materialized = 'table',
    schema = 'mobility',
    tags = ['hourly', 'mobility'],
    unique_key = 'process_id'
  )
}}

-- possible application statuses
{% set status_values = dbt_utils.get_column_values(
        table=ref('stg_deel_mobility__event_log'),
        column='details:status::string',
        where='details:status::string is not null',
        default=['None']
) %}

with events as (
    select
        event_id,
        process_id,
        details['status']::string as status,
        created_at
    from {{ ref('stg_deel_mobility__event_log') }}
    where type = 'STATUS'
),

final as (
    select
        process_id,
        {% for status in status_values %}
            min(case when status = '{{ status }}' then created_at end) as {{ status | lower }}_first_timestamp,
            max(case when status = '{{ status }}' then created_at end) as {{ status | lower }}_last_timestamp
        {% if not loop.last %},{% endif %}
        {% endfor %}
    from events
    group by 1
)

select * from final
