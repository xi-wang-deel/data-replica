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
        case
            when frb.business_unit = 'Payroll' then 'payroll'
            when frb.business_unit = 'Mobility' then 'mobility'
            when frb.business_unit = 'Incubation' then 'incubation'
            when frb.business_unit = 'PEO' then 'peo'
            when frb.business_unit = 'HRIS' then 'hris'
            when frb.business_unit = 'Financial Services' then 'financial_services'
            when frb.business_unit = 'EOR' then 'eor'
            when frb.business_unit = 'Contractor' then 'contractor'
            when frb.business_unit = 'Deel IT' then 'deel_it'
            else 'no_business_unit_attributed'
        end as business_unit_custom,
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
        sum(iff(new_revenue_type = 'SaaS Subscription', revenue_in_usd, 0)) as saas_revenue_usd,
        sum(iff(new_revenue_type = 'Services', revenue_in_usd, 0)) as service_revenue_usd,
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
        saas_revenue_usd,
        service_revenue_usd,
        revenue_usd,
        arr_usd
    from revenue_metrics_daily
)

select *
from final
