-- fact_ops_deelers_monthly.sql

{{
  config(
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = 'table',
    schema = 'ops',
    tags = ['daily']
  )
}}

{% set active_support_roles =
    {
     'Customer Support & Services': ('Customer Support Specialist', 'Customer Support Country Specialist', 'Customer Support Client Specialist'),
     'FinCrime': ('Fincrime Operations Specialist',),
     'FinTech Support': ('Fintech Support Specialist',),
     'Payment Operations': ('Payment Operations Specialist',)
    }
%}

with fact_ops_deeler_headcount as (
    select
        *,
        coalesce(boolor_agg(was_active_last_day_of_month) over (partition by worker_id, base_month), false) as month_was_active_last_day_of_month,
        coalesce(boolor_agg(was_active_first_day_of_month) over (partition by worker_id, base_month), false) as month_was_active_first_day_of_month,
        coalesce(boolor_agg(is_active_end_of_month_or_now) over (partition by worker_id, base_month), false) as month_is_active_end_of_month_or_now
    from {{ ref('fact_ops_deelers_daily') }}
    qualify row_number() over (partition by worker_id, base_month order by base_date desc) = 1 -- take the latest entry per month to get the current/EOM state
),

/*
    This model creates a version of fact_ops_deeler_headcount in the ops schema so that its accessible to a wider audience, as it doesn't contain sensitive information.
 */
final as (
    select
        -- Primary key
        unique_key,

        -- IDs
        worker_id,

        -- Strings
        preferred_name,
        work_email,
        department_top_level,
        ops_department,
        ops_subteam,
        department_tier_2,
        department_tier_3,
        department_tier_4,
        division,
        contract_country,
        simplified_job_title,
        job_title,
        manager_preferred_name,
        manager_work_email,
        manager_job_title,
        manager_simplified_job_title,
        role_type,

        -- Numerics
        monthly_role_type_count,

        -- Dates
        base_month,

        -- Booleans
        month_was_active_first_day_of_month as was_active_first_day_of_month,
        month_was_active_last_day_of_month as was_active_last_day_of_month,
        was_active_whole_month,
        was_hired_this_month,
        was_terminated_this_month,
        month_is_active_end_of_month_or_now as is_active_end_of_month_or_now,
        is_active_role_type

    from fact_ops_deeler_headcount
    -- this filter removes any workers that moved to another department this month
    -- this is to keep it consistent with the current fact_internal_cost numbers
    -- ultimately we probably want to track these movements instead of removing them
    where moved_out_of_cogs_this_month = false
)

select *
from final
