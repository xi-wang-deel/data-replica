{{config(
    materialized = "table",
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = "vitally",
    tags = ["vitally"]
)}}

with current_month_stats as (
    select
           ca.client_id,
           ca.count_total_contracts_active,
           ca.count_eor_contracts_active,
           ca.count_milestone_contracts_active,
           ca.count_fixed_contracts_active,
           ca.count_payg_contracts_active
    from {{ ref('client_activity') }} ca
    where to_char(ca.day, 'YYYY-MM') = to_char(current_timestamp(), 'YYYY-MM')
        and ca.is_month_last_day_or_now = 1
),

reve_stats as (
    select
        fr.profile_id,
        round(sum(iff(to_char(fr.revenue_date, 'YYYY-MM') = to_char(current_timestamp(), 'YYYY-MM'), fr.revenue_in_usd, 0)), 2) as mrr,
        round(sum(iff(rs.revenue_category = 'EOR' and to_char(fr.revenue_date, 'YYYY-MM') = to_char(current_timestamp(), 'YYYY-MM'), fr.revenue_in_usd, 0)), 2) as eor_mrr,
        round(sum(iff(rs.revenue_category = 'Contractor fees' and to_char(fr.revenue_date, 'YYYY-MM') = to_char(current_timestamp(), 'YYYY-MM'), fr.revenue_in_usd, 0)), 2) as contractor_mrr,
        round(sum(iff(rs.revenue_category = 'Deel shield' and to_char(fr.revenue_date, 'YYYY-MM') = to_char(current_timestamp(), 'YYYY-MM'), fr.revenue_in_usd, 0)), 2) as shield_mrr,
        round(sum(iff(rs.revenue_category not in ('EOR', 'Contractor fees', 'Deel shield') and to_char(fr.revenue_date, 'YYYY-MM') = to_char(current_timestamp(), 'YYYY-MM'), fr.revenue_in_usd, 0)), 2) as other_mrr,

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
       cl.client_id,
       cl.last_sf_contact_id,
       'client' as user_type,
       cl.last_organization_id as vitally_accounts_id,
       va.name as account_name,
       cl.created_at,
       cl.email,
       cl.domain,
       cl.domain_type,
       cl.name,
       cl.country_code,
       cl.last_paid_invoice,
       iff(cl.is_churn = true, 'Churned', 'Not churned') as status,

       -- METRICS
      cms.count_total_contracts_active,
      cms.count_eor_contracts_active,
      cms.count_milestone_contracts_active,
      cms.count_fixed_contracts_active,
      cms.count_payg_contracts_active,

      -- METRICS FROM REVENUE
      rs.mrr,
      rs.eor_mrr,
      rs.contractor_mrr,
      rs.shield_mrr,
      rs.other_mrr,

      rs.total_revenue,
      rs.total_eor_revenue,
      rs.total_contractor_revenue,
      rs.total_shield_revenue,
      rs.total_other_revenue

from {{ ref('dim_client') }} cl
left join current_month_stats cms
    on cms.client_id = cl.client_id
left join reve_stats rs
    on rs.profile_id = cl.client_id
left join {{ ref('vitally_accounts') }} va
    on va.organization_id = cl.last_organization_id