{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["attribution_model"]
) }}

with org_revenue_stream as (
select
    fr.organization_id,
    fr.revenue_date::date as day,
    round(sum(case when rs.revenue_stream = 'deelShield' then fr.revenue_in_usd end)) as shield_revenue,
    round(sum(case when rs.revenue_stream = 'deelPremium' then fr.revenue_in_usd end)) as premium_revenue,
    round(sum(case when rs.revenue_stream = 'equipment' then fr.revenue_in_usd end)) as equipment_revenue
from
    {{ ref('fact_revenues') }} as fr
    --analytics.dbt_revenue.fact_revenues as fr
        join {{ ref('dim_revenue_stream') }} as rs
             --analytics.dbt_revenue.dim_revenue_stream as rs
        on rs.revenue_stream_id = fr.revenue_stream_id
where
    rs.revenue_stream in ('deelShield', 'deelPremium', 'equipment')
group by 1,2
),

active_eor_contractors as (
select
    organization_id,
    count(case when contract_type in ('eor') then contract_id end) as active_eor,
    count(case when contract_type not in ('eor', 'employee') then contract_id end) as active_individual_contractor
from
    {{ ref('fact_contracts_activity') }} as ca
    --analytics.dbt_postgres_rds.fact_contracts_activity as ca
where
    ca.date = current_date()
group by 1
),

crypto_usage as (
select
    organization_id,
    date_trunc(day, issued_at)::date as day,
    count(invoice_id) as crypto_invoice_issued
from
    {{ ref('fact_invoices') }}
    --analytics.dbt_postgres_rds.fact_invoices
where
    currency = 'USDC'
group by 1,2
),

dpa_agreements as (
select
    organization_id,
    date_trunc(day, issued_at)::date as day,
    count(invoice_id) as dpa_issued
from
    {{ ref('fact_invoices') }}
    --analytics.dbt_postgres_rds.fact_invoices
where
    contract_id = -215
group by 1,2
)

select
    org.name,
    org.account_owner,
    org.company_size_segment,
    org.billing_country_code,
    org.first_payment_date,
    r.day,
    sum(r.shield_revenue) as shield_revenue,
    sum(r.premium_revenue) as premium_revenue,
    sum(r.equipment_revenue) as equipment_revenue,
    sum(c.active_eor) as active_eor,
    sum(c.active_individual_contractor) as active_individual_contractor,
    sum(cr.crypto_invoice_issued) as crypto_invoice_issued,
    sum(d.dpa_issued) as dpa_issued
from
    org_revenue_stream as r
    left join active_eor_contractors as c
        on c.organization_id = r.organization_id
    left join crypto_usage as cr
        on cr.organization_id = r.organization_id
        and cr.day = r.day
    left join dpa_agreements as d
        on d.organization_id = r.organization_id
        and d.day = r.day
    join {{ ref('dim_organization') }} as org
         --analytics.dbt_postgres_rds.dim_organization org
        on org.organization_id = r.organization_id
group by 1,2,3,4,5,6