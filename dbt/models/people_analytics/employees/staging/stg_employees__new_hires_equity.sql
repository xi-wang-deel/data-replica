-- stg_employees__new_hires_equity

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
        req_id,

        -- Strings
        employment_type,
        work_country,
        assignee,
        contract_type_deel,
        time_to_people_ops_complete,
        status,
        job_title,
        key,
        team_member_full_name,
        reporter,
        nationality_text,
        current_department,

        -- Numerics
        _row,
        replace(new_hire_grant_equity_amount, ',', '')::number as new_hire_grant_equity_amount,

        -- Booleans

        -- Dates
        start_date,
        created::date as created_date,

        -- Timestamps
        inserted_at,

        -- Semi-structured data

        -- Other
        current_timestamp() as loaded_at

    from {{ source('google_sheets_inhouse_ingestion', 'new_hires_equity') }}
)

select *
from final
where lower(status) = 'done'
