{{config(
    materialized = "table",
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = "vitally",
    tags = ["vitally"]
)}}

with current_month_stats as (
    select
           foa.organization_id,
           foa.total_contracts_active,
           foa.total_eor_contracts_active as eor_contracts_active,
           foa.contractor_contracts_active,
           foa.shield_contracts_active,

           foa.total_revenue as mrr,
           foa.eor_revenue as eor_mrr,
           foa.contractor_revenue as contractor_mrr,
           foa.shield_revenue as shield_mrr,
           round(foa.total_revenue - foa.eor_revenue - foa.contractor_revenue - foa.shield_revenue, 2) as other_mrr
    from {{ ref('fact_organization_activity') }} foa
    where to_char(foa.date, 'YYYY-MM') = to_char(current_timestamp(), 'YYYY-MM')
),

reve_stats as (
    select
        fr.organization_id,
        round(sum(fr.revenue_in_usd), 2) as total_revenue,
        round(sum(iff(rs.revenue_category = 'EOR', fr.revenue_in_usd, 0)), 2) as total_eor_revenue,
        round(sum(iff(rs.revenue_category = 'Contractor fees', fr.revenue_in_usd, 0)), 2) as total_contractor_revenue,
        round(sum(iff(rs.revenue_category = 'Deel shield', fr.revenue_in_usd, 0)), 2) as total_shield_revenue,
        round(sum(iff(rs.revenue_category not in ('EOR', 'Contractor fees', 'Deel shield'), fr.revenue_in_usd, 0)), 2) as total_other_revenue

    from {{ ref('fact_revenues') }} fr
    join {{ ref('dim_revenue_stream') }} rs
        on rs.revenue_stream_id = fr.revenue_stream_id
    group by 1
)

select
       po.organization_id,
       po.account_id as sf_account_id,
       po.created_date,
       po.first_payment_date,
       po.last_payment_date,
       po.name,
       po.domain,
       po.billing_country_code,
       po.source,
       po.company_segment,
       po.owner_id as sf_account_owner_id,
       po.account_owner as sf_account_owner,
       po.csm_id as sf_csm_id,
       po.csm as sf_csm,
       po.csm_email as sf_csm_email,

       -- METRICS FOR CURRENT MONTH
       cms.total_contracts_active,
       cms.eor_contracts_active,
       cms.contractor_contracts_active,
       cms.shield_contracts_active,
       cms.mrr,
       cms.eor_mrr,
       cms.contractor_mrr,
       cms.shield_mrr,
       cms.other_mrr,

       -- METRICS FROM REVENUE
       rs.total_revenue,
       rs.total_eor_revenue,
       rs.total_contractor_revenue,
       rs.total_shield_revenue,
       rs.total_other_revenue

from {{ ref('dim_organization') }} po
left join current_month_stats cms
    on cms.organization_id = po.organization_id
left join reve_stats rs
    on rs.organization_id = po.organization_id
