-- fact_ops_deelers_daily.sql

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
     'Customer Experience': ('Customer Support Specialist', 'Customer Support Country Specialist', 'Customer Support Client Specialist'),
     'FinCrime': ('Fincrime Operations Specialist',),
     'FinTech': ('Fintech Support Specialist', 'Payment Operations Specialist')
    }
%}

with fact_ops_deeler_headcount as (
    select
        *,
        case
            -- this catches contract changes
            -- when a worker changes contract, their current contract is terminated so they have a termination flag on this day
            -- for the purposes of this headcount model, we don't care that they changed contract so this logic checks if the worker was still active at the end of the month after being terminated
            when was_terminated_this_day and lead(worker_id) over (partition by worker_id order by base_date) is not null
                then false
            else was_terminated_this_day
        end as was_terminated_this_day_remove_contract_change,
        coalesce((
            lead(department_top_level) over (partition by worker_id order by base_date) != 'COGS'
            and department_top_level = 'COGS'
        ), false) as moved_out_of_cogs_this_day,
        coalesce((
            lag(department_top_level) over (partition by worker_id order by base_date) != 'COGS'
            and department_top_level = 'COGS'
        ), false) as moved_into_cogs_this_day
    from {{ ref('fact_ops_deeler_headcount') }}

),

deelers_absences as (
    select *
    from {{ ref('dim_deelers_absences') }}
),

headcount_terminated_this_month as (
    select
        *,
        boolor_agg(was_terminated_this_day_remove_contract_change)
            over (partition by worker_id, base_month)
            as was_terminated_this_month_remove_contract_change
    from fact_ops_deeler_headcount
),

headcount_with_role_type as (
    select
        *,
        case
            -- for previous months, take the flag for whether the worker was active the last day of the month and apply it only to the final day of the month
            when base_month < date_trunc(month, current_date) and base_date = last_day(base_date)
                then was_active_last_day_of_month
            -- for this month, check that the worker was not terminated at some point in the month and apply flag to current date
            when base_month = date_trunc(month, current_date) and base_date = current_date
                then not was_terminated_this_month_remove_contract_change
        end as is_active_end_of_month_or_now,
        count_if(is_active_end_of_month_or_now)
            over (partition by ops_department, coalesce(ops_subteam, 'NA'), simplified_job_title, base_month)
            as monthly_role_type_count,
        case
            -- this should obscure any role titles that have less than 3 people working in them by grouping together as "other".
            -- the reason for this is to protect the salary data
            when monthly_role_type_count < 3
                then 'Other'
            else replace(simplified_job_title, 'Payment Operations Associate', 'Payment Operations Specialist') -- hotfix from this https://letsdeel.slack.com/archives/C08E2N8656V/p1744307361589599?thread_ts=1743766318.902079&cid=C08E2N8656V
        end as role_type_obscured,
        case
        -- this creates a boolean to indicate whether a role type is actively contributing to workload.
        -- For most teams, this defaults to yes, but for some teams, only a subset of roles are actively contributing
        -- We determine that list in the set variable above.
            {% for dept, roles in active_support_roles.items() %}
                when ops_department = '{{ dept }}' and role_type_obscured in (
                    {% for role in roles %}
                        '{{ role }}'{% if not loop.last %}, {% endif %}
                    {% endfor %}
                ) then true
            {% endfor %}
            when ops_department in (
                {% for dept in active_support_roles.keys() %}
                    '{{ dept }}'{% if not loop.last %}, {% endif %}
                {% endfor %}
            ) then false
            else true
        end as is_active_role_type_obscured
    from headcount_terminated_this_month
),

/*
    This model creates a version of fact_ops_deeler_headcount in the ops schema so that its accessible to a wider audience, as it doesn't contain sensitive information.
 */
final as (
    select
        -- Primary key
        headcount.unique_key,

        -- IDs
        headcount.worker_id,

        -- Strings
        headcount.preferred_name,
        headcount.work_email,
        headcount.department_top_level,
        headcount.ops_department,
        headcount.ops_subteam,
        headcount.division,
        headcount.department_tier_2,
        headcount.department_tier_3,
        headcount.department_tier_4,
        headcount.contract_country,
        headcount.simplified_job_title,
        headcount.job_title,
        headcount.manager_preferred_name,
        headcount.manager_work_email,
        headcount.manager_job_title,
        headcount.manager_simplified_job_title,
        headcount.role_type_obscured as role_type,
        ooo.leave_duration_category as ooo_duration_type,
        case
            when
                headcount.base_date = ooo.pto_start_date
                and headcount.base_date = ooo.pto_end_date
                then 'OOO_START_AND_END_DATE'
            when headcount.base_date = ooo.pto_start_date
                then 'OOO_START_DATE'
            when headcount.base_date = ooo.pto_end_date
                then 'OOO_END_DATE'
            when headcount.base_date between ooo.pto_start_date and ooo.pto_end_date
                then 'OOO_MIDDLE_DATE'
        end as ooo_date_category,

        -- Dates
        headcount.base_month,
        headcount.base_date,

        -- Booleans
        case
            when headcount.base_date = date_trunc(month, headcount.base_date)
                then headcount.was_active_first_day_of_month
        end as was_active_first_day_of_month,
        case
            when headcount.base_date = last_day(headcount.base_date)
                then headcount.was_active_last_day_of_month
        end as was_active_last_day_of_month,
        headcount.was_active_whole_month,
        headcount.was_hired_this_month,
        headcount.was_hired_this_day,
        headcount.was_terminated_this_month_remove_contract_change as was_terminated_this_month,
        headcount.was_terminated_this_day_remove_contract_change as was_terminated_this_day,
        headcount.is_active_end_of_month_or_now,
        headcount.moved_out_of_cogs_this_day,
        headcount.moved_into_cogs_this_day,
        boolor_agg(headcount.moved_out_of_cogs_this_day)
            over (partition by headcount.worker_id, headcount.base_month)
            as moved_out_of_cogs_this_month,
        boolor_agg(headcount.moved_into_cogs_this_day) over (partition by headcount.worker_id, headcount.base_month) as moved_into_cogs_this_month,
        headcount.is_active_role_type_obscured as is_active_role_type,
        (ooo.worker_id is not null) as is_ooo_on_this_date,
        (headcount.base_date = ooo.pto_start_date) as is_ooo_start_date,
        (headcount.base_date = ooo.pto_end_date) as is_ooo_end_date,
        (
            headcount.base_date between ooo.pto_start_date and ooo.pto_end_date
            and headcount.base_date not in (ooo.pto_start_date, ooo.pto_end_date)
        ) as is_ooo_in_between_start_and_end_date,

        -- Numerics
        ooo.weeks_out as ooo_weeks_out,
        headcount.monthly_role_type_count,
        sum(--cumulative for pto_ytd (Cumulative days out in the current year)
            case -- Use the condition that determines if the worker is OOO on this specific date
                when (ooo.worker_id is not null)
                    then 1
                else 0
            end
        )
            over (
                partition by headcount.worker_id, date_trunc(year, headcount.base_date)
                order by headcount.base_date -- The window frame should remain the same: up to and including the current row.
                rows between unbounded preceding and current row
            ) as cumulative_ooo_days_ytd,

        sum(--  count distinct pto instances (based on pto_start_date)
            case  -- Check if the current date is the start date of a PTO period
                when
                    headcount.base_date = ooo.pto_start_date -- Check that this row actually has PTO data
                    and ooo.worker_id is not null
                    then 1
                else 0
            end
        )
            over (
                partition by headcount.worker_id, date_trunc(year, headcount.base_date)
                order by headcount.base_date
                rows unbounded preceding
            )
            as cumulative_distinct_ooo_instances_ytd,

        datediff(day, ooo.pto_start_date, headcount.base_date) + 1 --  cumulative for current pto instance (Day number within the current PTO instance)
            as ooo_instance_day_index

    from headcount_with_role_type as headcount
        left join deelers_absences as ooo
            on
                headcount.worker_id = ooo.worker_id
                and headcount.base_date between ooo.pto_start_date and ooo.pto_end_date

    where headcount.department_top_level = 'COGS'

    qualify row_number() over (partition by headcount.unique_key order by ooo.days_out desc) = 1
)

select *
from final
