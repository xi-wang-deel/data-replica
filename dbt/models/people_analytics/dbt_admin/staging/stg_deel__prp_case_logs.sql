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
        {{ dbt_utils.generate_surrogate_key (['worker_id', 'intake_date', 'case_type', 'case_details']) }} as unique_key,

        -- IDs
        worker_id,
        notice_period_paid,

        -- Strings
        start_date,
        department_head,
        case_details,
        name,
        severence,
        department,
        case_type,
        outcome,
        worker_type,
        country,
        manager,
        case_sub_type,
        exit_interview_status,
        prp_case_owner,
        job_title,
        prp_closed_date,
        currency,
        region,
        assigned_hrbp,
        planned_term_date,
        case_status,
        intake_date,

        -- Numerics
        tenure_months,
        _row,

        -- Booleans
        is_manager::boolean as is_manager,

        -- Dates

        -- Timestamps
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('google_sheets', 'prp_case_logs') }}
)

select *
from final
