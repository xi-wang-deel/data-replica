-- stg_deel__prp_case_logs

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
        -- Primary Key

        -- IDs
        notice_period_paid_not_worked_ as notice_period_paid,
        eid_ as worker_id,

        -- Strings
        contract_country_ as country,
        manager_ as manager,
        case_type_ as case_type,
        hod_ as department_head,
        pip_dpc_close_ as pip_close,
        prp_closed_date_ as prp_closed_date,
        disciplinary_action_ as disciplinary_action,
        case_status_ as case_status,
        prp_case_owner_ as prp_case_owner,
        worker_type_ as worker_type,
        pip_dpc_start_ as pip_start,
        currency_ as currency,
        department_ as department,
        job_title_ as job_title,
        intake_date_ as intake_date,
        team_member_name_ as name,
        hrbp_ as assigned_hrbp,
        case_details_ as case_details,
        start_date_ as start_date,
        outcome_ as outcome,
        region_ as region,
        planned_or_actual_term_date_mm_dd_yyyy_ as planned_term_date,
        exit_interview_ as exit_interview_status,

        -- Numerics
        _row,
        try_to_decimal(regexp_replace(severence_, '[^0-9.]', ''), 10, 2) as severance,
        tenure_months_ as tenure_months,

        -- Booleans
        people_manager_yes_no_::boolean as is_manager,
        -- Dates

        -- Timestamps
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('google_sheets', 'prp_case_logs') }}
)

select
    {{ dbt_utils.generate_surrogate_key (['worker_id', 'intake_date', 'case_type', 'case_details']) }} as unique_key,
    *
from final
