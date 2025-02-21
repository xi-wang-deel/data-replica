-- int_targets_horseman_region_segment_daily.sql

{{ config(
    materialized = 'table',
    schema = 'marketing',
    tags = ['daily']
) }}

with date_base as ( -- Bring in info of number of days in each month + % of current month, for ease of use in tracking dashboards
    select
        date_trunc(month, date) as date_month,
        count(*) as days_in_month,
        dayofmonth(current_date) - 1 as yesterday_day_of_month,
        iff(date_month = date_trunc(month, current_date - 1), yesterday_day_of_month / days_in_month, 1) as current_month_multiplier
    from {{ ref('int_date') }}
    group by 1
),

targets_smb1_adjusted as (
    select
        -- Timestamps
        target_month,
        -- Strings
        region,
        sub_region,
        segment,
        'SMB1' as sub_segment,
        qualifying_source_category,
        primary_product_code,
        -- Numerics
        0 as opportunities_new_logo_sales_qualified_target,
        0 as expected_mrr_new_logo_target,
        0 as opportunities_cross_sell_sales_qualified_target,
        0 as expected_mrr_cross_sell_target

    from {{ ref('stg_google_sheets_deel__horseman_subregion_sqo_targets') }}
    where segment = 'SMB'
),

-- The following few CTEs are for hotfixing issues due to dirty target input from a Google sheet. will be reverted once
-- input is fixed
targets_smb_adjusted as (
    select
        -- Timestamps
        target_month,
        -- Strings
        region,
        sub_region,
        segment,
        'SMB' as sub_segment,
        qualifying_source_category,
        primary_product_code,
        -- Numerics
        0 as opportunities_new_logo_sales_qualified_target,
        0 as expected_mrr_new_logo_target,
        0 as opportunities_cross_sell_sales_qualified_target,
        0 as expected_mrr_cross_sell_target

    from {{ ref('stg_google_sheets_deel__horseman_subregion_sqo_targets') }}
    where segment = 'SMB'
),

targets_smb_unioned as (
    select * from targets_smb_adjusted
    union
    select * from targets_smb1_adjusted
),

targets_smb_w_key as (
    select
        {{ dbt_utils.generate_surrogate_key(['target_month', 'region', 'sub_region', 'segment', 'sub_segment', 'qualifying_source_category',
            'primary_product_code']) }} as unique_key,
        *
    from targets_smb_unioned
),

opportunity_targets_2024 as (
    select * from {{ ref('stg_google_sheets_deel__horseman_subregion_sqo_targets') }}
    union all
    select * from targets_smb_w_key
),

opportunity_targets_2025 as (
    select * from {{ ref('stg_google_sheets_deel__horseman_subregion_sqo_targets_2025') }}
),

opportunity_targets_unioned as (
    select * from opportunity_targets_2024
    union
    select * from opportunity_targets_2025
),

revenue_targets as (
    select
        target_month,
        region,
        sub_region,
        segment,
        sub_segment,
        'no_qualifying_source_category_attributed' as qualifying_source_category,
        primary_product_code,
        {{ dbt_utils.generate_surrogate_key(['target_month', 'region', 'sub_region', 'segment', 'sub_segment', 'qualifying_source_category',
            'primary_product_code']) }} as unique_key,
        revenue_new_logo_target,
        organizations_new_logo_target,
        revenue_cross_sell_target,
        organizations_cross_sell_target,
        revenue_existing_business_target
    from {{ ref('stg_google_sheets_deel__subregion_revenue_targets_2025') }}
),

ranges_unioned as (
    select
        region,
        sub_region,
        segment,
        sub_segment,
        qualifying_source_category,
        primary_product_code,
        min(target_month) as start_date,
        max(target_month) as end_date
    from opportunity_targets_unioned
    group by all
    union
    select
        region,
        sub_region,
        segment,
        sub_segment,
        qualifying_source_category,
        primary_product_code,
        min(target_month) as start_date,
        max(target_month) as end_date
    from revenue_targets
    group by all
),

ranges as (
    select
        region,
        sub_region,
        segment,
        sub_segment,
        qualifying_source_category,
        primary_product_code,
        min(start_date) as start_date,
        max(end_date) as end_date
    from ranges_unioned
    group by all
),

date_spine as (
    select
        {{ dbt_utils.generate_surrogate_key(['d.date_month', 'r.region', 'r.sub_region', 'r.segment', 'r.sub_segment',
            'r.qualifying_source_category', 'r.primary_product_code']) }} as unique_key,
        d.*,
        r.region,
        r.sub_region,
        r.segment,
        r.sub_segment,
        r.qualifying_source_category,
        r.primary_product_code
    from
        date_base as d
        inner join ranges as r
            on d.date_month between r.start_date and r.end_date
),

final as (
    select
        id.date as reporting_date,
        ds.* exclude unique_key,
        case
            when
                ds.qualifying_source_category in ('Inbound Marketing Direct', 'Inbound Product', 'Direct Website Demo', 'In-App Demo', 'Self Sign Up')
                then 'Marketing'
            when ds.qualifying_source_category in ('Outbound AE', 'AE Outbound')
                then 'AE'
            when
                ds.qualifying_source_category in (
                    'Outbound SDR', 'Inbound Marketing Influenced', 'Inbound Marketing Influenced Demo',
                    'Inbound Partner Influenced', 'SDR Outbound', 'Marketing Influenced', 'Partner Influenced', 'CS Influenced'
                )
                then 'SDR'
            when ds.qualifying_source_category in ('Inbound Partner', 'Partner Demo', 'Partner Referral')
                then 'Partner'
            when ds.qualifying_source_category = 'CS Direct'
                then 'CS'
            else 'no_qualifying_horseman_attributed'
        end as qualifying_horseman,
        {{ dbt_utils.generate_surrogate_key(['id.date', 'ds.region', 'ds.sub_region', 'ds.segment', 'ds.sub_segment',
            'ds.qualifying_source_category', 'qualifying_horseman', 'ds.primary_product_code']) }} as unique_key,
        coalesce(otu.opportunities_new_logo_sales_qualified_target, 0) / ds.days_in_month as opportunities_new_logo_sales_qualified_target,
        coalesce(otu.expected_mrr_new_logo_target, 0) / ds.days_in_month as expected_mrr_new_logo_target,
        coalesce(otu.opportunities_cross_sell_sales_qualified_target, 0) / ds.days_in_month as opportunities_cross_sell_sales_qualified_target,
        coalesce(otu.expected_mrr_cross_sell_target, 0) / ds.days_in_month as expected_mrr_cross_sell_target,
        coalesce(rt.revenue_new_logo_target, 0) / ds.days_in_month as revenue_new_logo_target,
        coalesce(rt.organizations_new_logo_target, 0) / ds.days_in_month as organizations_new_logo_target,
        coalesce(rt.revenue_cross_sell_target, 0) / ds.days_in_month as revenue_cross_sell_target,
        coalesce(rt.organizations_cross_sell_target, 0) / ds.days_in_month as organizations_cross_sell_target
    from
        date_spine as ds
        inner join {{ ref('int_date') }} as id
            on ds.date_month = date_trunc(month, id.date)
        left join opportunity_targets_unioned as otu
            on ds.unique_key = otu.unique_key
        left join revenue_targets as rt
            on ds.unique_key = rt.unique_key
)

select * from final
