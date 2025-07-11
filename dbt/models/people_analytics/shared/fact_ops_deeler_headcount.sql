-- fact_ops_deeler_headcount.sql

{{
  config(
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    materialized = 'table',
    schema = 'shared',
    tags = ['daily']
  )
}}

{% set active_support_roles =
    {
     'Customer Support & Services': 'Customer Support Specialist',
     'Customer Support & Services': 'Customer Support Country Specialist',
     'Customer Support & Services': 'Customer Support Client Specialist',
     'FinCrime': 'Fincrime Operations Specialist',
     'FinTech Support': 'Fintech Support Specialist',
     'Payment Operations': 'Payment Operations Specialist'
    }
%}

with work_emails as (
    select
        worker_id,
        work_email
    from
        {{ ref('dim_workers_source') }}
    where organization_id = 'a791b0d2-a87a-4e81-89c8-36908f7bd193'
),

internal_department_costs as (
    select
        *,
        ops_department as department, -- refactor department to take the org restructure into account
        sum(headcount) over (partition by department, simplified_job_title, base_month) as monthly_role_type_count,
        case
            -- this should obscure any role titles that have less than 3 people working in them by grouping together as "other".
            -- the reason for this is to protect the salary data
            when monthly_role_type_count < 3
                then 'Other'
            else replace(simplified_job_title, 'Payment Operations Associate', 'Payment Operations Specialist') -- hotfix from this https://letsdeel.slack.com/archives/C08E2N8656V/p1744307361589599?thread_ts=1743766318.902079&cid=C08E2N8656V
        end as role_type,
        case
        -- this creates a boolean to indicate whether a role type is actively contributing to workload.
        -- For most teams, this defaults to yes, but for some teams, only a subset of roles are actively contributing
        -- We determine that list in the set variable above.
            {% for dept, role in active_support_roles.items() %}
                when department = '{{ dept }}' and role_type = '{{ role }}' then true
            {% endfor %}
            when department in (
                {% for dept in active_support_roles.keys() %}
                    '{{ dept }}'{% if not loop.last %}, {% endif %}
                {% endfor %}
            ) then false
            else true
        end as is_active_role_type -- TODO: eventually get seed to check what kind of cases each role type works on
    from {{ ref('fact_internal_department_costs') }}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['f.worker_id', 'f.base_month']) }} as unique_key,
        f.base_month,
        f.worker_id,
        f.preferred_name,
        we.work_email,
        f.department_top_level,
        f.ops_department,
        f.department_tier_2,
        f.department_tier_3,
        f.department_tier_4,
        idc.role_type,
        f.contract_country,
        f.simplified_job_title,
        f.job_title,
        f.was_active_first_day_of_month,
        f.was_active_last_day_of_month,
        f.was_active_whole_month,
        f.was_hired_this_month,
        f.was_terminated_this_month,
        idc.is_active_role_type
    from {{ ref('fact_workers_daily_activity') }} as f
        left join work_emails as we
            on f.worker_id = we.worker_id
        left join internal_department_costs as idc
            on f.base_month = idc.base_month and f.ops_department = idc.ops_department and f.simplified_job_title = idc.simplified_job_title

    qualify row_number() over (partition by f.worker_id, f.base_month order by f.base_date desc) = 1 -- gets the latest monthly entry for the worker
)

select * from final
