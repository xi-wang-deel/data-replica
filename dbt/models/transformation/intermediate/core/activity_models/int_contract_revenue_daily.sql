-- int_contract_revenue_daily.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily', 'core']
  )
}}

with revenues as ( -- get all revenues records
    select
        frb.* exclude organization_id,
        rs.is_saas,
        rs.is_recurring,
        rs.is_unrealized_commitment_fee,
        case
            when frb.business_unit is not null then lower(replace(trim(frb.business_unit), ' ', '_'))
            else 'no_business_unit_attributed'
        end as business_unit_custom,
        /*
         * The condition block checks whether a business unit is not null and applies the following 3 consecutive steps:
         *
         * - Trim: Removes any leading or trailing blank spaces.
         * - Replace: Replaces any spaces within the value with underscores
         * - Lower: Converts the string to lowercase.
         *
         * If null, it assigns 'no_business_unit_attributed'.
         */
        frb.organization_id::text as organization_id
    from {{ ref('fact_revenues_base') }} as frb
        left join {{ ref('stg_deel_revenue__revenue_streams') }} as rs
            on frb.revenue_stream_id = rs.revenue_stream_id
),

revenue_metrics_daily as ( -- group by day and list key revenue KPIs at contract level
    select
        coalesce(contract_id::int::text, 'no_contract_attributed') as contract_id,
        coalesce(organization_id::int::text, 'no_organization_attributed') as organization_id, -- todo: how do we handle this, move upstream?
        coalesce(business_unit_custom, 'no_business_unit_attributed') as business_unit,
        coalesce(primary_product_code, 'no_primary_product_attributed') as primary_product_code,
        revenue_date::date as reporting_date,
        sum(iff(org_product_lifecycle_status = 'new_logo', revenue_in_usd, 0)) as new_logo_revenue_usd,
        sum(iff(org_product_lifecycle_status = 'new_logo' and is_saas = true, revenue_in_usd, 0)) as new_logo_saas_revenue_usd,
        sum(iff(org_product_lifecycle_status = 'cross_sell', revenue_in_usd, 0)) as cross_sell_revenue_usd,
        sum(iff(org_product_lifecycle_status = 'cross_sell' and is_saas = true, revenue_in_usd, 0)) as cross_sell_saas_revenue_usd,
        sum(iff(org_product_lifecycle_status = 'existing_business', revenue_in_usd, 0)) as existing_business_revenue_usd,
        sum(iff(org_product_lifecycle_status = 'existing_business' and is_saas = true, revenue_in_usd, 0)) as existing_business_saas_revenue_usd,
        sum(iff(new_revenue_type = 'SaaS Subscription', revenue_in_usd, 0)) as saas_revenue_usd,
        sum(iff(new_revenue_type = 'SaaS Subscription' and governing_company = 'Deel', revenue_in_usd, 0)) as saas_revenue_deel_governed_usd,
        sum(iff(new_revenue_type = 'Services', revenue_in_usd, 0)) as service_revenue_usd,
        sum(iff(is_recurring = true, revenue_in_usd, 0)) as recurring_revenue_usd,
        sum(iff(is_unrealized_commitment_fee, revenue_in_usd, 0)) as unrealized_commitment_revenue_usd,
        sum(revenue_in_usd) as revenue_usd,
        sum(arr_in_usd) as arr_usd
    from revenues
    where
        revenue_date is not null
        and revenue_date::date <= current_date()
    group by 1, 2, 3, 4, 5
),

final as ( -- combine date spine and key revenue metrics at contract level
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'organization_id', 'contract_id', 'business_unit', 'primary_product_code']) }}
            as unique_key,
        reporting_date,
        organization_id,
        contract_id,
        business_unit,
        primary_product_code,
        new_logo_revenue_usd,
        cross_sell_revenue_usd,
        existing_business_revenue_usd,
        new_logo_saas_revenue_usd,
        cross_sell_saas_revenue_usd,
        existing_business_saas_revenue_usd,
        saas_revenue_usd,
        saas_revenue_deel_governed_usd,
        service_revenue_usd,
        recurring_revenue_usd,
        unrealized_commitment_revenue_usd,
        revenue_usd,
        arr_usd
    from revenue_metrics_daily
)

select *
from final
