-- int_payroll_settings_activity_daily.sql

{{ config(
    materialized = 'incremental',
    incremental_strategy = 'delete+insert',
    transient = false,
    schema = 'payroll',
    unique_key = 'unique_key',
    on_schema_change = 'ignore',
    tags = ['daily', 'weekly_full_refresh']
) }}

with date_spine as (
    select
        date as calendar_date,
        is_month_last_day_or_now,
        is_week_last_day_or_now,
        is_quarter_last_day_or_now,
        is_year_last_day_or_now
    from {{ ref('int_date') }}
    where
        date <= current_date
    {% if is_incremental() %}
            and date >= (select max(calendar_date) - interval '1 day' from {{ this }})
    {% endif %}
),

payroll_settings as (
    select
        ps.payroll_settings_id,
        ps.payroll_legal_entity_id,
        ps.created_at::date as created_at_date,
        date_trunc(month, ps.created_at)::date as created_at_month,
        coalesce(ps.deactivated_at, '2999-01-01')::date as deactivated_at_date,
        date_trunc(month, coalesce(ps.deactivated_at, '2999-01-01'))::date as deactivated_at_month
    from {{ ref('stg_deel_employment__payroll_settings') }} as ps
    -- adding join with legal entity to remove fake entities
        inner join {{ ref('int_legal_entity') }} as le
            on ps.payroll_legal_entity_id = le.legal_entity_id
),

settings_activity as (
    select distinct
        ds.*,
        ps.payroll_settings_id,
        ps.payroll_legal_entity_id,
        ps.created_at_date = ds.calendar_date as is_first_active_day,
        ps.created_at_month = date_trunc(month, ds.calendar_date) as is_first_active_month,
        ps.deactivated_at_date = ds.calendar_date as is_last_active_day,
        ps.deactivated_at_month = date_trunc(month, ds.calendar_date) as is_last_active_month
    from date_spine as ds
        inner join payroll_settings as ps
            on ds.calendar_date between ps.created_at_date and ps.deactivated_at_date
),

count_active_payroll_settings as ( --TODO: move cte to an entity activity model
    select
        calendar_date,
        payroll_legal_entity_id,
        count(*) as count_active_payroll_settings
    from settings_activity
    where is_last_active_day = false
    group by 1, 2
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['sa.calendar_date', 'sa.payroll_settings_id']) }} as unique_key,
        sa.payroll_settings_id,
        sa.payroll_legal_entity_id,
        -- Strings
        -- Numerics
        -- Booleans
        coalesce(caps.count_active_payroll_settings, 0) >= 2 as has_entity_several_active_settings,
        sa.is_first_active_day,
        sa.is_last_active_day,
        sa.is_first_active_month,
        sa.is_last_active_month,
        iff(sa.is_month_last_day_or_now = 1, true, false) as is_month_last_day_or_now,
        iff(sa.is_week_last_day_or_now = 1, true, false) as is_week_last_day_or_now,
        iff(sa.is_quarter_last_day_or_now = 1, true, false) as is_quarter_last_day_or_now,
        iff(sa.is_year_last_day_or_now = 1, true, false) as is_year_last_day_or_now,
        -- Dates
        sa.calendar_date

    from settings_activity as sa
        left join count_active_payroll_settings as caps
            on
                sa.calendar_date = caps.calendar_date
                and sa.payroll_legal_entity_id = caps.payroll_legal_entity_id
)

select *
from final
