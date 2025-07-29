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
     'Customer Support & Services': ('Customer Support Specialist', 'Customer Support Country Specialist', 'Customer Support Client Specialist'),
     'FinCrime': ('Fincrime Operations Specialist',),
     'FinTech Support': ('Fintech Support Specialist',),
     'Payment Operations': ('Payment Operations Specialist',)
    }
%}

with fact_ops_deeler_headcount as (
    select
        *,
        case
            when was_terminated_this_day and was_active_last_day_of_month
                then true
            else was_terminated_this_day
        end as was_terminated_this_day_remove_contract_change,
        case
            when was_terminated_this_month and was_active_last_day_of_month
                then true
            else was_terminated_this_month
        end as was_terminated_this_month_remove_contract_change,
        case
            -- for previous months, take the flag for whether the worker was active the last day of the month and apply it only to the final day of the month
            when base_month < date_trunc(month, current_date) and base_date = last_day(base_date)
                then was_active_last_day_of_month
            -- for this month, check that the worker was not terminated at some point in the month and apply flag to current date
            when base_month = date_trunc(month, current_date) and base_date = current_date
                then not max(was_terminated_this_month_remove_contract_change)
        end as is_active_end_of_month_or_now,
        count_if(is_active_end_of_month_or_now) over (partition by ops_department, simplified_job_title, base_month) as monthly_role_type_count,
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
    from {{ ref('fact_ops_deeler_headcount') }}

    group by all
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
        department_tier_2,
        department_tier_3,
        department_tier_4,
        contract_country,
        simplified_job_title,
        job_title,
        role_type_obscured as role_type,

        -- Dates
        base_month,
        base_date,

        -- Booleans
        case
            when base_date = date_trunc(month, base_date)
                then was_active_first_day_of_month
        end as was_active_first_day_of_month,
        case
            when base_date = last_day(base_date)
                then was_active_last_day_of_month
        end as was_active_last_day_of_month,
        was_active_whole_month,
        was_hired_this_month,
        was_hired_this_day,
        was_terminated_this_month_remove_contract_change as was_terminated_this_month,
        was_terminated_this_day_remove_contract_change as was_terminated_this_day,
        is_active_end_of_month_or_now,
        is_active_role_type_obscured as is_active_role_type

    from fact_ops_deeler_headcount
    where department_top_level = 'COGS'
)

select *
from final
