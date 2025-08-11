-- fact_prp_case_logs

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'admin',
    tags = ['people']
  )
}}

with final as (
    select
        unique_key,
        worker_id,
        name,
        country,
        region,
        currency,
        worker_type,
        is_manager,
        manager,
        department,
        department_head,
        job_title,
        try_to_date(trim(start_date), 'MM/DD/YYYY') as start_date,
        tenure_months,
        case_type,
        case_status,
        case_details,
        intake_date,
        prp_case_owner,
        assigned_hrbp,
        disciplinary_action,
        try_to_date(trim(pip_start), 'MM/DD/YYYY') as pip_start_date,
        pip_close as pip_close_date,
        try_to_date(trim(prp_closed_date), 'MM/DD/YYYY') as prp_closed_date,
        outcome,
        notice_period_paid,
        severance,
        try_to_date(trim(planned_term_date), 'MM/DD/YYYY') as planned_term_date,
        exit_interview_status
    from {{ ref('stg_deel__prp_case_logs') }}
)

select *
from final
