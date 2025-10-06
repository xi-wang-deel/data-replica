-- im_headcount_requests_clean

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'information_mart',
    tags = ['people'],
    )
}}

with src as (
    select *
    from {{ ref('stg_employees__headcount_tracker') }}
),

prep as (
    select
        nullif(trim(key), '') as request_key,
        nullif(trim(req_id), '') as original_req_id,
        nullif(trim(eid), '') as employee_id,

        case
            when hc_type_clean_ ilike '%#N/A%' then null
            else nullif(trim(hc_type_clean_), '')
        end as headcount_type,

        case
            when backfill_type ilike '%#N/A%' then null
            else nullif(trim(backfill_type), '')
        end as backfill_type_detail,

        case
            when reason_for_role ilike '%#N/A%' then null
            else nullif(trim(reason_for_role), '')
        end as reason_for_role,

        try_to_timestamp_ntz(created) as created_ts_utc,
        try_to_timestamp_ntz(resolved) as resolved_ts_utc,

        nullif(trim(hiring_manager), '') as hiring_manager_email,
        nullif(trim(department_head_text_), '') as department_head,
        nullif(trim(job_title), '') as job_title,
        nullif(trim(team_member_full_name), '') as backfill_team_member_name,
        nullif(trim(finance_department), '') as finance_department,
        nullif(trim(current_department), '') as current_department_path,
        nullif(trim(country), '') as country,

        nullif(trim(sales_region_text_), '') as sales_region,
        nullif(trim(sales_sub_region_text_), '') as sales_sub_region,
        nullif(trim(sales_segment_text_), '') as sales_segment,
        nullif(trim(sales_product_line_text_), '') as sales_product_line,

        type_of_change_to_existing_approved_headcount as raw_change_type,

        nullif(trim(summary), '') as request_summary,
        nullif(trim(region_tech_), '') as tech_region,

        case
            when market_tier ilike '%#N/A%' then null
            else nullif(trim(market_tier), '')
        end as market_tier,

        try_to_number(
            nullif(trim(number_of_headcount_requested), '')
        )::number(9, 0) as headcount_requested,

        coalesce(upper(trim(duplicate)) in ('TRUE', 'YES', 'Y', '1'), false) as is_marked_duplicate

    from src
    where not (trim(key) is null and hc_type_clean_ ilike '%#N/A%')
),

final as (
    select
        request_key,
        original_req_id,
        employee_id,
        headcount_type,

        backfill_type_detail,

        case
            when backfill_type_detail ilike 'Internal transfer due to promotion or reorganization'
                then 'Internal Transfer - Promotion/Reorg'
            when backfill_type_detail ilike 'Internal transfer through QRMP'
                then 'Internal Transfer - QRMP'
            when backfill_type_detail ilike 'Internal transfer into open req'
                then 'Internal Transfer - Open Req'
            when backfill_type_detail ilike 'For termination (up-leveling existing role)'
                then 'Termination - Up-Level'
            when backfill_type_detail ilike 'For termination (no level change)'
                then 'Termination - Same Level'
            when backfill_type_detail is null then null
            else 'Other'
        end as backfill_reason_category,

        reason_for_role,

        created_ts_utc,
        resolved_ts_utc,
        date_trunc('month', created_ts_utc)::date as created_month,
        date_trunc('month', resolved_ts_utc)::date as resolved_month,

        hiring_manager_email,
        department_head,
        job_title,
        backfill_team_member_name,
        finance_department,
        current_department_path,
        country,

        sales_region,
        sales_sub_region,
        sales_segment,
        sales_product_line,

        case
            when raw_change_type ilike '%#N/A%' then null
            when nullif(trim(raw_change_type), '') is null then null
            when raw_change_type ilike 'Up-level approved headcount' then 'Up-Level'
            when raw_change_type ilike 'Change planned start date%' then 'Start Date Change'
            when raw_change_type ilike 'Change Job Profile%' then 'Job Definition Change'
            when raw_change_type ilike 'Update country tier%' then 'Country Tier Update'
            when raw_change_type ilike 'Update Department or transferring plan headcount'
                then 'Department/Transfer'
            else trim(raw_change_type)
        end as change_type_existing_headcount,

        request_summary,
        tech_region,
        market_tier,
        headcount_requested,
        is_marked_duplicate
    from prep
)

select * from final
