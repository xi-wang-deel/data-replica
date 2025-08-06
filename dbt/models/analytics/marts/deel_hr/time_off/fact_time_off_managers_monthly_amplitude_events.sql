-- fact_time_off_managers_monthly_amplitude_events.sql

{{ config(
    materialized = 'view',
    unique_key = 'unique_key',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['daily']
) }}


with
final as (

    select *

    from {{ ref('int_time_off_managers_monthly_amplitude_events') }}

)

select *
from final
