-- sales_attainment_quotas.sql

{{ config(
    schema = 'sales',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = 'table',
    enabled = false
) }}

with date_spine as (
    select
        date as quota_date,
        max(day) over (partition by month) as num_days_in_month
    from {{ ref('dim_date') }}
    where date between '2022-01-01' and current_date
),

quotas as (
    select * from {{ ref('stg_google_sheets_deel__sales_attainment_quotas') }}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['ds.quota_date', 'q.user_id']) }} as unique_key,
        ds.quota_date,
        q.user_id,
        q.user_name,
        q.start_date,
        q.months_in_deel,
        q.termination_date,
        q.fully_ramped,
        q.ramp_percentage,
        q.segment,
        q.region,
        q.subregion,
        q.role,
        q.manager,
        q.new_biz_quota / ds.num_days_in_month as new_biz_quota,
        q.expansion_quota / ds.num_days_in_month as expansion_quota,
        q.total_quota / ds.num_days_in_month as total_quota,
        q.new_biz_credited_rev / ds.num_days_in_month as revenue_credited_new_biz,
        q.expansion_credited_rev / ds.num_days_in_month as revenue_credited_expansion,
        q.total_revenue_credited / ds.num_days_in_month as revenue_credited_total

    from
        date_spine as ds
        left join quotas as q
            on date_trunc('month', ds.quota_date) = q.quota_month

)

select * from final
