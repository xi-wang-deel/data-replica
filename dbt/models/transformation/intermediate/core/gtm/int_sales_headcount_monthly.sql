--int_sales_headcount_monthly.sql

{{ config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily']
) }}

with users_daily as (
    select *
    from {{ ref('int_salesforce_users_daily') }}
    where is_active
),

ramp_schedule as (
    select * from {{ ref('sales_ramp_schedules') }}
),

salesforce_activities as (
    select * from {{ ref('tmp_salesforce_activities') }}
),

users_daily_enhanced as ( -- Add manual role mapping and ramp timing to each user x headcount month
    select
        user_id,
        date_trunc('month', partition_date) as headcount_month,
        coalesce(region, 'no_region_attributed') as region,
        coalesce(sub_region, 'no_sub_region_attributed') as sub_region,
        case
            when segment like '%;%' then 'SMB'
            when segment is null then 'no_segment_attributed'
            else segment
        end as segment,
        -- this case statement comes from Mario's mapping. We will have to re-do this after the salesforce-user-overhaul is finished ~ end Q2 '24.
        case
            when role in ('Account Executive (New Business)', 'Account Executive', 'Account Executive (Hybrid)') then 'AE'
            when role in ('Account Executive (Client Development)', 'Global Workforce Consultant') then 'GWC'
            when role in ('Sales Development Representative (Outbound)', 'Sales Development Representative (Inbound)') then 'SDR'
        end as sales_role,
        -- the 15 days added ensure that if a rep starts after the 15th their ramp will start on month later
        date_trunc(month, user_created_at + interval '15 days') as ramp_start_month,
        datediff(months, ramp_start_month, headcount_month) as months_since_ramp_start
    from users_daily
    -- If current date is the 15th of the month or before, use yesterday's snapshot. If not use the 15th, to get the head count mid-month
    where dayofmonth(partition_date) = iff(dayofmonth(current_date) <= 15, dayofmonth(current_date) - 1, 15)
),

user_activities as ( -- Identify in which months each user has had at least one activity
    select distinct
        date_trunc('month', activity_date) as activity_month,
        activity_owner_id
    from salesforce_activities
),

users_daily_ramp as (
    select
        ude.user_id,
        ude.headcount_month,
        ude.region,
        ude.sub_region,
        ude.segment,
        ude.sales_role,
        -- If the user is not on ramp in the given month, set ramp_percentage to 1
        coalesce(rs.ramp_percentage, 1) as ramp_percentage
    from
        users_daily_enhanced as ude
        -- Ramp percentages are set on monthly basis since ramp_start; get the right percentage for each headcount month
        left join ramp_schedule as rs
            on
                ude.segment = rs.segment
                and ude.sales_role = rs.sales_role
                and ude.months_since_ramp_start >= rs.months_since_start_min
                and ude.months_since_ramp_start <= rs.months_since_start_max
),

aggregated as ( -- Rollup subtotals on the final grain dims to get number of sales employees ramped + active
    select
        udr.headcount_month,
        udr.region,
        udr.sub_region,
        udr.segment,
        'no_business_unit_attributed' as business_unit,
        'no_primary_product_attributed' as primary_product_code,
        count(case when udr.sales_role = 'AE' and ua.activity_owner_id is not null then 1 end) as ae_active,
        count(case when udr.sales_role = 'GWC' and ua.activity_owner_id is not null then 1 end) as gwc_active,
        count(case when udr.sales_role = 'SDR' and ua.activity_owner_id is not null then 1 end) as sdr_active,
        sum(case when udr.sales_role = 'AE' then udr.ramp_percentage end) as ae_ramped,
        sum(case when udr.sales_role = 'GWC' then udr.ramp_percentage end) as gwc_ramped,
        sum(case when udr.sales_role = 'SDR' then udr.ramp_percentage end) as sdr_ramped
    from
        users_daily_ramp as udr
        left join user_activities as ua
            on
                udr.user_id = ua.activity_owner_id
                and udr.headcount_month = ua.activity_month
    group by cube (1, 2, 3, 4)
),

coalesced_rollups as ( -- Fill out nulls for rollup rows
    select
        headcount_month,
        coalesce(region, 'all_regions') as region,
        coalesce(sub_region, 'all_sub_regions') as sub_region,
        coalesce(segment, 'all_segments') as segment,
        business_unit,
        primary_product_code,
        ae_active,
        gwc_active,
        sdr_active,
        ae_ramped,
        gwc_ramped,
        sdr_ramped
    from aggregated
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['headcount_month', 'region', 'sub_region', 'segment', 'business_unit',
            'primary_product_code']) }} as unique_key,
        *
    from coalesced_rollups
)

select * from final
