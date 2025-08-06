-- stg_deel__hcp_requests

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
        req_id,
        nullif(eid, '')::number as worker_id,

        -- Strings
        summary,
        type_of_change_to_existing_approved_headcount,
        hiring_manager,
        department_head_text as department_head,
        key,
        finance_department,
        sales_product_line_text as sales_product_line,
        sales_sub_region_text as sales_sub_region,
        status,
        updated_month,
        region_tech as region,
        sales_region_text as sales_region,
        team_member_full_name,
        backfill_type,
        resolved as resolved_at,
        current_department,
        created as created_at,
        job_title,
        country,
        sales_segment_text as sales_segment,
        reason_for_role,
        linked_issues,

        -- Numerics
        nullif(number_of_headcount_requested, '')::number as number_of_headcount_requested,
        _row::number as _row,
        nullif(market_tier, '')::number as market_tier,

        -- Booleans

        -- Dates

        -- Timestamps
        inserted_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('google_sheets_inhouse_ingestion', 'hcp_requests') }}
)

select *
from final
