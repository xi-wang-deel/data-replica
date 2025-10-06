-- stg_data_team__jobs_to_be_done_attributes.sql

{{ config(
    materialized = 'view',
    schema = 'data_team',
    tags = ['daily']
) }}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['job_name', 'start_event', 'end_event']) }} as unique_key,
        job_name,
        start_event,
        end_event,
        time_limit_minutes,
        vertical,
        team,
        start_event_property_name,
        start_event_property_values,
        end_event_property_name,
        end_event_property_values
    from {{ ref('jobs_to_be_done_attributes') }}
)

select *
from final
