-- fact_entities_activity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = '_surrogate_key',
    schema = 'payroll',
    tags = ['hourly']
) }}

with dim_date as (
    select distinct date as date
    from {{ ref('dim_date') }}
    where date <= current_date()
),

entities_with_payroll as (
    select
        payroll_legal_entity_id,
        payroll_event_id,
        payroll_event_type,
        payroll_event_type = 'PARALLEL' as is_parallel_payroll,
        experience_type,
        is_soft_gp_enabled,
        has_embedded_payroll_enabled,
        cycle_start_date,
        cycle_end_date
    from {{ ref('int_payroll_events') }}
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['dim_date.date', 'ewp.payroll_event_id']) }} as _surrogate_key,
        ewp.payroll_legal_entity_id,
        ewp.payroll_event_id,

        -- Strings
        ewp.payroll_event_type,
        ewp.experience_type,

        -- Numerics
        -- Booleans
        ewp.is_parallel_payroll,
        ewp.is_soft_gp_enabled,
        ewp.has_embedded_payroll_enabled,

        -- Dates
        dim_date.date as activity_date

        -- Timestamps

    from dim_date
        inner join entities_with_payroll as ewp
            on
                dim_date.date between ewp.cycle_start_date and ewp.cycle_end_date
)

select *
from final
