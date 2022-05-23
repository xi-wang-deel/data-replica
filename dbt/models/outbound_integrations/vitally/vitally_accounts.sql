{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = "vitally",
    tags = ["hourly", "vitally"]
) }}

with clients_stats as (
    select
        vu.vitally_accounts_id,
        -- in progress contracts
        sum(count_total_contracts_active) as count_total_contracts_active,
        sum(count_eor_contracts_active) as count_eor_contracts_active,
        sum(count_milestone_contracts_active) as count_milestone_contracts_active,
        sum(count_fixed_contracts_active) as count_fixed_contracts_active,
        sum(count_payg_contracts_active) as count_payg_contracts_active,
        sum(count_shielded_contracts_active) as count_shielded_contracts_active,
        -- other statuses
        sum(count_new_contracts) as count_new_contracts,
        sum(count_waiting_for_client_sign_contracts) as count_waiting_for_client_sign_contracts,
        sum(count_waiting_for_contractor_sign_contracts) as count_waiting_for_contractor_sign_contracts,
        sum(count_waiting_for_employee_sign_contracts) as count_waiting_for_employee_sign_contracts
    from {{ ref('vitally_users') }} vu
    where user_type = 'client'
    group by 1
),

mrr as (
    select
        m.organization_id,
        sum(m.revenue_amount) as mrr,
        sum(iff(m.pricing_group = 'eor', m.revenue_amount, 0)) as eor_mrr,
        sum(iff(m.pricing_group = 'contractor', m.revenue_amount, 0)) as contractor_mrr,
        sum(iff(m.pricing_group = 'shield', m.revenue_amount, 0)) as shield_mrr,
        sum(iff(m.pricing_group = 'other', m.revenue_amount, 0)) as other_mrr
    from {{ ref('fact_mrr') }} m
    where m.month = date_trunc(month, current_date)
    group by 1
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
       'https://admin.deel.network/organizations/' || po.organization_id || '/overview' as admin_link,
       po.created_date,
       po.first_payment_date,
       po.last_payment_date,
       po.name,
       po.domain,
       po.billing_country_code,
       po.has_early_invoice_processing,
       po.source,
       po.company_segment,
       po.owner_id as sf_account_owner_id,
       po.account_owner as sf_account_owner,
       po.account_owner_email as sf_account_owner_email,
       po.csm_id as sf_csm_id,
       po.csm as sf_csm,
       po.csm_email as sf_csm_email,
       -- CHURN
       case
           when po.is_churn = true then 'Churned'
           when po.is_churn = false then 'Not churned'
       end as status,
       -- CONTRACT STATS
       cs.count_total_contracts_active,
       cs.count_eor_contracts_active,
       cs.count_milestone_contracts_active,
       cs.count_fixed_contracts_active,
       cs.count_payg_contracts_active,
       cs.count_shielded_contracts_active,
       cs.count_new_contracts,
       cs.count_waiting_for_client_sign_contracts,
       cs.count_waiting_for_contractor_sign_contracts,
       cs.count_waiting_for_employee_sign_contracts,

       -- MRR
       mrr.mrr,
       mrr.eor_mrr,
       mrr.contractor_mrr,
       mrr.shield_mrr,
       mrr.other_mrr,

       -- METRICS FROM REVENUE
       rs.total_revenue,
       rs.total_eor_revenue,
       rs.total_contractor_revenue,
       rs.total_shield_revenue,
       rs.total_other_revenue

from 
    {{ ref('dim_organization') }} po
    left join clients_stats cs
        on cs.vitally_accounts_id = po.organization_id
    left join reve_stats rs
        on rs.organization_id = po.organization_id
    left join mrr
        on mrr.organization_id = po.organization_id
