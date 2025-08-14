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
        notice_period_paid_not_worked as notice_period_paid,
        eid::number as worker_id,

        -- Strings
        contract_country as country,
        manager,
        case_type,
        hod as department_head,
        disciplinary_action,
        case_status,
        prp_case_owner,
        worker_type,
        currency,
        department,
        job_title,
        team_member_name as name,
        hrbp as assigned_hrbp,
        case_details,
        outcome,
        region,
        exit_interview as exit_interview_status,

        -- Numerics
        _row::number as _row,
        try_to_decimal(regexp_replace(severence, '[^0-9.]', ''), 10, 2) as severance,
        nullif(tenure_months, '')::number as tenure_months,

        -- Booleans
        nullif(people_manager_yesno, '')::boolean as is_manager,
        -- Dates
        try_to_date(trim(prp_closed_date), 'MM/DD/YYYY') as prp_closed_date,
        try_to_date(trim(intake_date), 'MM/DD/YYYY') as intake_date,
        try_to_date(trim(start_date), 'MM/DD/YYYY') as start_date,
        try_to_date(trim(planned_or_actual_term_date_mmddyyyy), 'MM/DD/YYYY') as planned_term_date,
        try_to_date(trim(pipdpc_close), 'MM/DD/YYYY') as pip_close_date,
        try_to_date(trim(pipdpc_start), 'MM/DD/YYYY') as pip_start_date,

        -- Timestamps
        inserted_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('google_sheets_inhouse_ingestion', 'prp_case_logs') }}
)

select
    {{ dbt_utils.generate_surrogate_key (['worker_id', 'intake_date', 'case_type', 'case_details']) }} as unique_key,
    *
from final
