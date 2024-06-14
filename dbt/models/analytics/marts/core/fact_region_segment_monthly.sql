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

with final as (
    select
        unique_key,
        reporting_month,
        region,
        sub_region,
        segment,
        accounts_marketing_qualified,
        accounts_sales_ready,
        accounts_sales_working,

        -- Opportunities Sales Qualified
        opportunities_sales_qualified,
        opportunities_new_business_sales_qualified,
        opportunities_upsell_sales_qualified,
        opportunities_cross_sell_sales_qualified,
        opportunities_marketing_sales_qualified,
        opportunities_ae_sales_qualified,
        opportunities_sdr_sales_qualified,
        opportunities_partner_sales_qualified,
        opportunities_new_business_marketing_sales_qualified,
        opportunities_upsell_marketing_sales_qualified + opportunities_cross_sell_marketing_sales_qualified
            as opportunities_existing_business_marketing_sales_qualified,
        opportunities_new_business_ae_sales_qualified,
        opportunities_upsell_ae_sales_qualified + opportunities_cross_sell_ae_sales_qualified
            as opportunities_existing_business_ae_sales_qualified,
        opportunities_new_business_sdr_sales_qualified,
        opportunities_upsell_sdr_sales_qualified + opportunities_cross_sell_sdr_sales_qualified
            as opportunities_existing_business_sdr_sales_qualified,
        opportunities_new_business_partner_sales_qualified,
        opportunities_upsell_partner_sales_qualified + opportunities_cross_sell_partner_sales_qualified
            as opportunities_existing_business_partner_sales_qualified,

        -- Opportunities Closed
        opportunities_closed,
        opportunities_new_business_closed,
        opportunities_upsell_closed,
        opportunities_cross_sell_closed,

        -- Opportunities Closed Won
        opportunities_closed_won,
        opportunities_new_business_closed_won,
        opportunities_upsell_closed_won,
        opportunities_cross_sell_closed_won,
        opportunities_marketing_closed_won,
        opportunities_ae_closed_won,
        opportunities_sdr_closed_won,
        opportunities_partner_closed_won,
        opportunities_new_business_marketing_closed_won,
        opportunities_upsell_marketing_closed_won + opportunities_cross_sell_marketing_closed_won
            as opportunities_existing_business_marketing_closed_won,
        opportunities_new_business_ae_closed_won,
        opportunities_upsell_ae_closed_won + opportunities_cross_sell_ae_closed_won
            as opportunities_existing_business_ae_closed_won,
        opportunities_new_business_sdr_closed_won,
        opportunities_upsell_sdr_closed_won + opportunities_cross_sell_sdr_closed_won
            as opportunities_existing_business_sdr_closed_won,
        opportunities_new_business_partner_closed_won,
        opportunities_upsell_partner_closed_won + opportunities_cross_sell_partner_closed_won
            as opportunities_existing_business_partner_closed_won

    from {{ ref('int_gtm_region_monthly') }}
)

select *
from final
