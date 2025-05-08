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
        eid,

        -- Strings
        assignee,
        deel_email_address,
        termination_reason,
        department_people_,
        acquired_company_hire,
        current_department,
        termination_reason_code_vol_,
        personal_email_deel_,
        personal_email,
        manager_text_,
        summary,
        team_member_full_name,
        hrbp,
        eligible_for_rehire,
        is_a_people_manager,
        regrettable_non_regrettable,
        termination_type,
        status,
        finalised_end_date_time,
        priority,
        created,
        issue_type,
        termination_date_people_,
        employee_location,
        termination_reason_code_invol_,
        updated,

        -- Numerics
        _row,

        -- Booleans

        -- Dates

        -- Timestamps
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('google_sheets', 'termination_tracker') }}
)

select *
from final
