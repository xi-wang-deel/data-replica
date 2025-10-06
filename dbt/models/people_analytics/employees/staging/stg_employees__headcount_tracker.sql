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
        nullif(eid, '')::number as eid,

        -- Strings
        hc_type_clean as hc_type_clean_,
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
        sales_sub_region_text as sales_sub_region_text_,
        sales_product_line_text as sales_product_line_text_,
        sales_region_text as sales_region_text_,
        type_of_change_to_existing_approved_headcount,
        department_head_text as department_head_text_,
        key,
        summary,
        current_department,
        sales_segment_text as sales_segment_text_,
        duplicate,
        region_tech as region_tech_,

        -- Numerics
        nullif(market_tier, '')::number as market_tier,
        nullif(number_of_headcount_requested, '')::number as number_of_headcount_requested,
        _row::number as _row,

        -- Booleans

        -- Dates

        -- Timestamps
        inserted_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('google_sheets_inhouse_ingestion', 'headcount_tracker') }}
)

select *
from final
