-- stg_employees__termination_tracker

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'employees',
    tags = ['people']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        try_to_number(eid) as worker_id,

        -- Strings
        assignee,
        deel_email_address as work_email,
        termination_reason,
        department_people as department,
        acquired_company_hire as acquired_org,
        current_department,
        termination_reason_code_vol,
        -- personal_email_deel_,
        personal_email,
        manager_text as manager_name,
        summary,
        team_member_full_name,
        hrbp,
        eligible_for_rehire,
        regrettable_non_regrettable as termination_impact,
        termination_type,
        status,
        priority,
        issue_type,
        employee_location as worker_location,
        termination_reason_code_invol,

        -- Numerics
        _row,

        -- Booleans
        is_a_people_manager::boolean as is_manager,
        -- Dates
        termination_date_people::date as termination_date_people,
        final_termination_date::date as final_termination_date,

        -- Timestamps
        inserted_at::timestamp as inserted_at,
        created::timestamp as created_at,
        updated::timestamp as updated_at,
        finalised_end_date_time::timestamp as finalized_at

        -- Semi-structured data

        -- Other

    from {{ source('google_sheets_inhouse_ingestion', 'termination_tracker') }}
    where lower(trim(team_member_full_name)) != 'test'
)

select *
from final
