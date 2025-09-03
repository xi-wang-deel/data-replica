-- stg_deel__tr_tickets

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
        try_to_number(eid) as worker_id,

        -- Strings
        status,
        request_type,
        key,
        additional_rationale_or_notes,
        team_member_full_name,
        deel_email_address as work_email,
        summary,
        reporter,

        -- Numerics
        _row,

        -- Booleans

        -- Dates
        termination_date_people::date as termination_date,

        -- Timestamps
        inserted_at,
        updated as updated_at,
        created as created_at

        -- Semi-structured data

        -- Other

    from {{ source('google_sheets_inhouse_ingestion', 'tr_tickets') }}
)

select *
from final
where summary not ilike '%test%'
