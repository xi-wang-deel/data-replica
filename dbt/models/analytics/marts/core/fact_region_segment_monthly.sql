-- fact_region_monthly

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    unique_key = 'unique_key',
    tags = ['daily', 'core']
  )
}}
with date_base as ( -- import month values for date spine
    select distinct date_trunc(month, date) as date
    from {{ ref('dim_date') }}
    where date <= current_date()
),

region_segment_product_spine as (
    select * from {{ ref('region_segment_product_values') }}
),

date_spine as (
    select
        {{ dbt_utils.generate_surrogate_key(['d.date', 'rsps.region', 'rsps.sub_region', 'rsps.segment',
            'rsps.business_unit', 'rsps.primary_product_code']) }} as unique_key,
        d.date as reporting_month,
        rsps.region,
        rsps.sub_region,
        rsps.segment,
        rsps.business_unit,
        rsps.primary_product_code
    from
        date_base as d,
        region_segment_product_spine as rsps
),

organizations as ( -- get active organizations
    select
        date as reporting_month,
        coalesce(region, 'no_region_attributed') as region,
        coalesce(sub_region, 'no_sub_region_attributed') as sub_region,
        coalesce(segment, 'no_segment_attributed') as segment,
        coalesce(business_unit, 'no_business_unit_attributed') as business_unit,
        coalesce(primary_product_code, 'no_primary_product_attributed') as primary_product_code,
        count(distinct case when is_organization_active_monthly = true then organization_id end) as active_organizations,
        count(distinct case when is_organization_revenue_contributing = true then organization_id end) as rev_contributing_organizations
    from {{ ref('fact_organization_monthly') }}
    group by all
),

organizations_with_key as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'region', 'sub_region', 'segment', 'business_unit',
            'primary_product_code']) }} as unique_key,
        *
    from organizations
),

final as (
    select
        ds.unique_key,
        ds.reporting_month,
        ds.region,
        ds.sub_region,
        ds.segment,
        gtm.accounts_marketing_qualified,
        gtm.accounts_sales_ready,
        gtm.accounts_sales_working,
        o.active_organizations,
        o.rev_contributing_organizations,

        -- Opportunities Sales Qualified
        gtm.opportunities_sales_qualified,
        gtm.opportunities_new_business_sales_qualified,
        gtm.opportunities_upsell_sales_qualified,
        gtm.opportunities_cross_sell_sales_qualified,
        gtm.opportunities_marketing_sales_qualified,
        gtm.opportunities_ae_sales_qualified,
        gtm.opportunities_sdr_sales_qualified,
        gtm.opportunities_partner_sales_qualified,
        gtm.opportunities_new_business_marketing_sales_qualified,
        gtm.opportunities_upsell_marketing_sales_qualified + gtm.opportunities_cross_sell_marketing_sales_qualified
            as opportunities_existing_business_marketing_sales_qualified,
        gtm.opportunities_new_business_ae_sales_qualified,
        gtm.opportunities_upsell_ae_sales_qualified + gtm.opportunities_cross_sell_ae_sales_qualified
            as opportunities_existing_business_ae_sales_qualified,
        gtm.opportunities_new_business_sdr_sales_qualified,
        gtm.opportunities_upsell_sdr_sales_qualified + gtm.opportunities_cross_sell_sdr_sales_qualified
            as opportunities_existing_business_sdr_sales_qualified,
        gtm.opportunities_new_business_partner_sales_qualified,
        gtm.opportunities_upsell_partner_sales_qualified + gtm.opportunities_cross_sell_partner_sales_qualified
            as opportunities_existing_business_partner_sales_qualified,

        -- Opportunities Closed
        gtm.opportunities_closed,
        gtm.opportunities_new_business_closed,
        gtm.opportunities_upsell_closed,
        gtm.opportunities_cross_sell_closed,

        -- Opportunities Closed Won
        gtm.opportunities_closed_won,
        gtm.opportunities_new_business_closed_won,
        gtm.opportunities_upsell_closed_won,
        gtm.opportunities_cross_sell_closed_won,
        gtm.opportunities_marketing_closed_won,
        gtm.opportunities_ae_closed_won,
        gtm.opportunities_sdr_closed_won,
        gtm.opportunities_partner_closed_won,
        gtm.opportunities_new_business_marketing_closed_won,
        gtm.opportunities_upsell_marketing_closed_won + gtm.opportunities_cross_sell_marketing_closed_won
            as opportunities_existing_business_marketing_closed_won,
        gtm.opportunities_new_business_ae_closed_won,
        gtm.opportunities_upsell_ae_closed_won + gtm.opportunities_cross_sell_ae_closed_won
            as opportunities_existing_business_ae_closed_won,
        gtm.opportunities_new_business_sdr_closed_won,
        gtm.opportunities_upsell_sdr_closed_won + gtm.opportunities_cross_sell_sdr_closed_won
            as opportunities_existing_business_sdr_closed_won,
        gtm.opportunities_new_business_partner_closed_won,
        gtm.opportunities_upsell_partner_closed_won + gtm.opportunities_cross_sell_partner_closed_won
            as opportunities_existing_business_partner_closed_won

    from
        date_spine as ds
        left join {{ ref('int_gtm_region_monthly') }} as gtm
            on ds.unique_key = gtm.unique_key
        left join organizations_with_key as o
            on ds.unique_key = o.unique_key
)

select *
from final
