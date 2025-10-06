-- int_contract_revenue_monthly.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily', 'core']
  )
}}

with date_base as (
    select date_trunc(month, date) as reporting_month
    from {{ ref('int_date') }}
    where date <= current_date
    group by 1
),

contracts as (
    select
        contract_id,
        hris_profile_id,
        coalesce(payroll_legal_entity_id, client_legal_entity_id) as legal_entity_id,
        msa_contract_id,
        business_unit,
        primary_product_code,
        contract_type_main,
        date_trunc(month, activated_at::date) as activated_month,
        date_trunc(month, coalesce(deactivated_at::date, current_date)) as deactivated_month
    from {{ ref('int_contracts') }}
    where contract_type_main in ('gp', 'peo')
),

monthly_sor_workers_by_entity as (
    select distinct
        d.reporting_month,
        c.legal_entity_id,
        c.contract_id,
        c.hris_profile_id,
        c.business_unit,
        c.primary_product_code,
        count(distinct c.contract_id)
            over (partition by c.legal_entity_id, d.reporting_month, c.contract_type_main)
            as num_workers_in_entity_at_month
    from contracts as c
        left join date_base as d
            on d.reporting_month between c.activated_month and c.deactivated_month
),

sor_contract_revenue as (
    select
        r.revenue_key,
        r.revenue_date,
        r.organization_id,
        w.legal_entity_id,
        contracts.msa_contract_id,
        contracts.contract_id,
        contracts.hris_profile_id,
        s.business_unit,
        s.primary_product_code,
        iff(lower(r.new_revenue_type) = 'saas subscription', div0(r.revenue_in_usd, coalesce(w.num_workers_in_entity_at_month, 1)), 0)
            as saas_revenue_usd,
        iff(r.new_revenue_type = 'Services', div0(r.revenue_in_usd, coalesce(w.num_workers_in_entity_at_month, 1)), 0) as service_revenue_usd,
        div0(r.revenue_in_usd, coalesce(w.num_workers_in_entity_at_month, 1)) as revenue_usd

    from {{ ref('fact_revenues_base') }} as r
        left join {{ ref('stg_deel_revenue__revenue_streams') }} as s
            on r.revenue_stream_id = s.revenue_stream_id
        left join {{ ref('int_child_invoices') }} as i
            on
                r.invoice_id = i.invoice_id
                and s.primary_product_code in ('gp', 'usp', 'peo') -- Only join to SoR products as we'll use invoice's entity to assign worker only for those products
        left join monthly_sor_workers_by_entity as w
            on
                i.recipient_legal_entity_id = w.legal_entity_id
                and date_trunc('month', r.revenue_date) = w.reporting_month
                and s.primary_product_code = w.primary_product_code
        left join contracts
            on coalesce(w.contract_id, r.contract_id) = contracts.contract_id
    where s.primary_product_code in ('gp', 'usp', 'peo') -- take only revenue for "Contracted Workers"
),

non_sor_revenue_monthly as (
    select
        date_trunc(month, reporting_date) as reporting_month,
        contract_id,
        organization_id,
        business_unit,
        primary_product_code,
        sum(saas_revenue_usd) as saas_revenue_usd,
        sum(service_revenue_usd) as service_revenue_usd,
        sum(revenue_usd) as revenue_usd
    from {{ ref('int_contract_revenue_daily') }}
    where primary_product_code not in ('gp', 'usp', 'peo')
    group by all
),

combined as (
    select
        date_trunc('month', revenue_date) as reporting_month,
        coalesce(organization_id::int::text, 'no_organization_attributed') as organization_id,
        coalesce(contract_id::int::text, 'no_contract_attributed') as contract_id,
        coalesce(business_unit, 'no_business_unit_attributed') as business_unit,
        coalesce(primary_product_code, 'no_primary_product_attributed') as primary_product_code,
        sum(saas_revenue_usd) as saas_revenue_usd,
        sum(service_revenue_usd) as service_revenue_usd,
        sum(revenue_usd) as revenue_usd
    from sor_contract_revenue
    group by all

    union all

    select
        reporting_month,
        organization_id,
        contract_id,
        business_unit,
        primary_product_code,
        saas_revenue_usd,
        service_revenue_usd,
        revenue_usd
    from non_sor_revenue_monthly
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'organization_id', 'contract_id', 'business_unit', 'primary_product_code']) }}
            as unique_key,
        reporting_month,
        organization_id,
        contract_id,
        business_unit,
        primary_product_code,
        saas_revenue_usd,
        service_revenue_usd,
        revenue_usd
    from combined
)

select *
from final
