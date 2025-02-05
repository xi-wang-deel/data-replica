-- admin_panel_sales_deel_quota_attainment.sql

{{ config(
    materialized = 'table',
    transient = true,
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'deel_admin_panel',
    tags = ['deel_admin_panel', 'daily']
) }}

with working as (
    select
        month_date,
        user_id,
        name as user_name,
        email as user_email,
        manager as user_manager,
        manager_email as user_manager_email,
        title as user_job_title,
        role as user_role,
        sales_role as user_sales_role,
        region as user_region,
        quota_category,
        quota_sub_category,
        month_quota,
        month_attainment,
        monthly_quota_weighting,
        case
            when role = 'Global Workforce Consultant' and quota_sub_category = 'new_logo' then true
            when role = 'Account Executive' and quota_category = 'Bookings' and quota_sub_category = 'cross_sell' then true
            else false
        end as is_excluded_from_table,
        row_number() over (partition by user_id, month_date, quota_category, quota_sub_category order by date desc) as row_number_for_single_select-- the data is at the daily level but the devs needc monthly so we need the last day of the month
    from {{ ref('deel_quota_comp_multipliers') }}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['month_date', 'user_id', 'quota_category']) }} as unique_id,
        month_date,
        user_id,
        user_name,
        user_email,
        user_manager,
        user_manager_email,
        user_job_title,
        user_role,
        user_sales_role,
        user_region,
        quota_category,
        max(monthly_quota_weighting) as quota_weighting,
        sum(month_quota) as total_month_quota,
        sum(month_attainment) as total_month_attainment,
        round((total_month_attainment / total_month_quota) * 100, 2) as attainment_perc
    from working
    where
        row_number_for_single_select = 1
        and not is_excluded_from_table
        and month_quota > 0
    group by all

)

select * from final
order by month_date, quota_category
