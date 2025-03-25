-- dim_dashboard_attrition_daily
{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'marts',
    tags = ['people'],
    )
}}

with final as (
    select
        d.calendar_date,
        d.year,
        d.quarter_num,
        d.month_num,
        d.month_name,
        d.year_month,
        d.year_quarter,
        d.is_last_day_of_month,
        d.is_first_day_of_month,
        d.relative_period,
        ws.worker_id,
        ws.historical_worker_status,
        ws.is_active,
        ws.is_future_start,
        ws.is_terminated,
        case
            when d.is_last_day_of_month = 1 then ws.is_active
            else 0
        end as dashboard_headcount,
        case when d.is_last_day_of_month = 1 then ws.is_future_start else 0 end as dashboard_future_starts,
        core.preferred_name,
        core.job_title,
        core.start_date,
        core.end_date,
        core.department,
        core.department_top_level,
        core.department_tier_2,
        core.department_tier_3,
        core.finance_department,
        core.termination_impact,
        core.termination_type,
        core.termination_reason,
        core.department_head,
        core.manager_preferred_name,
        core.manager_level_2,
        core.manager_level_3,
        core.region,
        case when ws.is_terminated = 1 and core.termination_type = 'Voluntary' then 1 else 0 end as is_voluntary,
        case when ws.is_terminated = 1 and core.termination_type = 'Involuntary' then 1 else 0 end as is_involuntary,
        case when ws.is_terminated = 1 and core.termination_impact = 'Regrettable' then 1 else 0 end as is_regrettable,
        case when ws.is_terminated = 1 and core.termination_impact = 'Non-regrettable' then 1 else 0 end as is_non_regrettable
    from {{ ref('dim_deel_dates') }} as d
        inner join {{ ref('daily_worker_status') }} as ws on d.calendar_date = ws.calendar_date
        inner join {{ ref('im_worker_profile') }} as core on ws.worker_id = core.worker_id
)

select
    {{ dbt_utils.generate_surrogate_key (['calendar_date', 'worker_id']) }} as unique_key,
    *
from final
