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
        eid as worker_id,

        -- Strings
        summary,
        type_of_change_to_existing_approved_headcount,
        hiring_manager,
        department_head_text_ as department_head,
        key,
        finance_department,
        sales_product_line_text_ as sales_product_line,
        sales_sub_region_text_ as sales_sub_region,
        status,
        updated_month,
        region_tech_ as region,
        sales_region_text_ as sales_region,
        team_member_full_name,
        backfill_type,
        resolved as resolved_at,
        current_department,
        created as created_at,
        job_title,
        country,
        sales_segment_text_ as sales_segment,
        reason_for_role,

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

    from {{ source('google_sheets', 'hcp_requests') }}
)

select *
from final
