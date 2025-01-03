-- fact_payroll_settings_monthly.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    unique_key = 'unique_key',
    tags = ['daily']
) }}

with date_spine as (
    select date_trunc(month, date) as calendar_month
    from {{ ref('dim_date') }}
    where date <= current_date
),

payroll_settings as (
    select
        payroll_settings_id,
        payroll_legal_entity_id,
        date_trunc(month, created_at)::date as created_at_month,
        date_trunc(month, coalesce(deactivated_at, '2999-01-01'))::date as deactivated_at_month
    from {{ ref('stg_deel_employment__payroll_settings') }}
),

settings_activity as (
    select distinct
        ds.calendar_month,
        ps.payroll_settings_id,
        ps.payroll_legal_entity_id,
        ps.created_at_month = ds.calendar_month as is_first_active_month,
        ps.deactivated_at_month = ds.calendar_month as is_last_active_month
    from date_spine as ds
        inner join payroll_settings as ps
            on ds.calendar_month between ps.created_at_month and ps.deactivated_at_month
),

count_active_payroll_settings as ( --TODO: move cte to an entity activity model
    select
        calendar_month,
        payroll_legal_entity_id,
        count(*) as count_active_payroll_settings
    from settings_activity
    where is_last_active_month = false
    group by 1, 2
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['sa.calendar_month', 'sa.payroll_settings_id']) }} as unique_key,
        sa.payroll_settings_id,
        sa.payroll_legal_entity_id,
        -- Strings
        -- Numerics
        -- Booleans
        coalesce(caps.count_active_payroll_settings, 0) >= 2 as has_entity_several_active_settings,
        sa.is_first_active_month,
        sa.is_last_active_month,
        -- Dates
        sa.calendar_month

    from settings_activity as sa
        left join count_active_payroll_settings as caps
            on
                sa.calendar_month = caps.calendar_month
                and sa.payroll_legal_entity_id = caps.payroll_legal_entity_id
)

select *
from final
