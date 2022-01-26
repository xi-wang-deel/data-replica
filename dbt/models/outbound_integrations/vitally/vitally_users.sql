{{config(
    materialized = "table",
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = "vitally",
    tags = ["vitally"]
)}}

with active_contract_stats as (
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

other_contract_statuses as (
    select
        c.client_profile_id as client_id,
        sum(iff(c.status = 'new', 1, 0)) as count_new_contracts,
        sum(iff(c.status = 'waiting_for_client_sign', 1, 0)) as count_waiting_for_client_sign_contracts,
        sum(iff(c.status = 'waiting_for_contractor_sign', 1, 0)) as count_waiting_for_contractor_sign_contracts,
        sum(iff(c.status = 'waiting_for_employee_sign', 1, 0)) as count_waiting_for_employee_sign_contracts
    from {{ ref('fact_contracts') }} c
    group by 1

),

mrr_for_active_contracts as (
    select
        fc.client_profile_id,
        case
            when fc.contract_type_group in ('eor') then 'eor'
            when is_deel_shield = true then 'shield'
            when fc.contract_type_group in ('milestone', 'fixed', 'payg') then 'contractor'
            else 'other'
        end as pricing_group,
        sum(pricing_amount_usd) as pricing_amount_usd
    from {{ ref('fact_contracts') }} fc
    where fc.is_active_now = true
    group by 1,2
),

mrr_stats_per_client as (
    select
        mrr.client_profile_id,
        sum(mrr.pricing_amount_usd) as mrr,
        sum(iff(mrr.pricing_group = 'eor', mrr.pricing_amount_usd, 0)) as eor_mrr,
        sum(iff(mrr.pricing_group = 'contractor', mrr.pricing_amount_usd, 0)) as contractor_mrr,
        sum(iff(mrr.pricing_group = 'shield', mrr.pricing_amount_usd, 0)) as shield_mrr,
        sum(iff(mrr.pricing_group = 'other', mrr.pricing_amount_usd, 0)) as other_mrr
    from mrr_for_active_contracts mrr
    group by 1
),

reve_stats as (
    select
        fr.profile_id,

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
       org.name as account_name,
       cl.created_at,
       cl.email,
       cl.domain,
       cl.domain_type,
       cl.name,
       cl.country_code,
       cl.last_paid_invoice,
       iff(cl.is_churn = true, 'Churned', 'Not churned') as status,

       -- CONTRACT STATS - in progress
       acs.count_total_contracts_active,
       acs.count_eor_contracts_active,
       acs.count_milestone_contracts_active,
       acs.count_fixed_contracts_active,
       acs.count_payg_contracts_active,

       -- CONTRACT STATS - other statuses
       ocs.count_new_contracts,
       ocs.count_waiting_for_client_sign_contracts,
       ocs.count_waiting_for_contractor_sign_contracts,
       ocs.count_waiting_for_employee_sign_contracts,

       -- METRICS FROM REVENUE
       mrr.mrr,
       mrr.eor_mrr,
       mrr.contractor_mrr,
       mrr.shield_mrr,
       mrr.other_mrr,

       rs.total_revenue,
       rs.total_eor_revenue,
       rs.total_contractor_revenue,
       rs.total_shield_revenue,
       rs.total_other_revenue

from {{ ref('dim_client') }} cl
left join {{ ref('dim_organization') }} org
    on org.organization_id = cl.last_organization_id
left join active_contract_stats acs
    on acs.client_id = cl.client_id
left join other_contract_statuses ocs
    on ocs.client_id = cl.client_id
left join reve_stats rs
    on rs.profile_id = cl.client_id
left join mrr_stats_per_client mrr
    on mrr.client_profile_id = cl.client_id