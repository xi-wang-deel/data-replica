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
        eid as worker_id,
        req_id,

        -- Strings
        created as created_at,
        status,
        key,
        job_title,
        summary,
        country,
        type_of_change_to_existing_approved_headcount,
        team_member_full_name,
        linked_issues,
        resolved as resolved_at,
        updated_month,
        current_department,
        backfill_type,
        hiring_manager,
        region_tech_ as region,
        reason_for_role,
        finance_department,

        -- Numerics
        number_of_headcount_requested,
        _row,
        market_tier,

        -- Booleans

        -- Dates

        -- Timestamps
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('google_sheets', 'ipo_requests') }}
)

select *
from final
