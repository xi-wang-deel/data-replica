-- im_combined_requests

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'information_mart',
    tags = ['people'],
    )
}}

with base as (
    select
        'HCP' as request_type,
        req_id,
        worker_id,
        summary,
        type_of_change_to_existing_approved_headcount,
        hiring_manager,
        department_head,
        key,
        finance_department,
        sales_product_line,
        sales_sub_region,
        status,
        updated_month,
        region,
        sales_region,
        team_member_full_name,
        backfill_type,
        nullif(resolved_at, '')::date as resolved_at,
        current_department,
        created_at::date as created_at,
        job_title,
        country,
        sales_segment,
        number_of_headcount_requested,
        _row,
        market_tier,
        _fivetran_synced,
        null as linked_issues,
        reason_for_role as reason_for_role
    from {{ ref('stg_deel__hcp_requests') }}

    union all

    select
        'IPO' as request_type,
        req_id,
        worker_id,
        summary,
        type_of_change_to_existing_approved_headcount,
        hiring_manager,
        null as department_head,
        key,
        finance_department,
        null as sales_product_line,
        null as sales_sub_region,
        status,
        updated_month,
        region,
        null as sales_region,
        team_member_full_name,
        backfill_type,
        resolved_at::date as resolved_at,
        current_department,
        created_at::date as created_at,
        job_title,
        country,
        null as sales_segment,
        number_of_headcount_requested,
        _row,
        market_tier,
        _fivetran_synced,
        linked_issues,
        coalesce(reason_for_role, '2025 Plan') as reason_for_role
    from {{ ref('stg_deel__ipo_requests') }}
),

clean as (
    select
        base.*,
        regexp_replace(
            trim(base.current_department, '/ '),          -- kill leading/trailing “ /”
            '(\\s*//\\s*){2,}',                           -- two-or-more “ // ” in a row
            ' // '                                        -- replace with one
        ) as dept_clean
    from base
)

select
    c.*,
    hc.manager_preferred_name,
    split(c.dept_clean, ' // ') as department_chain,
    array_size(split(c.dept_clean, ' // ')) as chain_length,
    split_part(c.dept_clean, ' // ', -1) as department,
    split_part(c.dept_clean, ' // ', -2) as department_tier_2,
    split_part(c.dept_clean, ' // ', -3) as department_tier_3,
    split_part(c.dept_clean, ' // ', -4) as department_tier_4,
    datediff('day', c.created_at, c.resolved_at) as days_to_resolution  -- Days to resolution
from clean as c
    left join {{ ref('dim_deel_employees_hris_cleaned') }} as hc
        on c.hiring_manager = hc.work_email
