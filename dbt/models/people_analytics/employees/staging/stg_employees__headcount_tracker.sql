-- stg_employees__headcount_tracker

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
        eid,

        -- Strings
        hc_type_clean_,
        created_month,
        hiring_manager,
        updated_month,
        job_title,
        team_member_full_name,
        created,
        backfill_type,
        reason_for_role,
        finance_department,
        country,
        resolved,
        sales_sub_region_text_,
        sales_product_line_text_,
        sales_region_text_,
        type_of_change_to_existing_approved_headcount,
        department_head_text_,
        key,
        summary,
        current_department,
        sales_segment_text_,
        duplicate,
        region_tech_,

        -- Numerics
        market_tier,
        number_of_headcount_requested,
        _row,

        -- Booleans

        -- Dates

        -- Timestamps
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('google_sheets', 'headcount_tracker') }}
)

select *
from final
