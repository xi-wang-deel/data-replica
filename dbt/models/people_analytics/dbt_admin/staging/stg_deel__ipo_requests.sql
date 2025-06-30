-- stg_deel__ipo_requests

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
        nullif(eid, '')::number as worker_id,
        nullif(req_id, '') as req_id,

        -- Strings
        nullif(created, '') as created_at,
        nullif(status, '') as status,
        nullif(key, '') as key,
        nullif(job_title, '') as job_title,
        nullif(summary, '') as summary,
        nullif(country, '') as country,
        nullif(type_of_change_to_existing_approved_headcount, '') as type_of_change_to_existing_approved_headcount,
        nullif(team_member_full_name, '') as team_member_full_name,
        nullif(linked_issues, '') as linked_issues,
        nullif(resolved, '') as resolved_at,
        nullif(updated_month, '') as updated_month,
        nullif(current_department, '') as current_department,
        nullif(backfill_type, '') as backfill_type,
        nullif(hiring_manager, '') as hiring_manager,
        nullif(region_tech, '') as region,
        nullif(reason_for_role, '') as reason_for_role,
        nullif(finance_department, '') as finance_department,

        -- Numerics
        number_of_headcount_requested::number as number_of_headcount_requested,
        _row,
        market_tier::number as market_tier,

        -- Booleans

        -- Dates

        -- Timestamps
        inserted_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('google_sheets_inhouse_ingestion', 'ipo_requests') }}
)

select *
from final
