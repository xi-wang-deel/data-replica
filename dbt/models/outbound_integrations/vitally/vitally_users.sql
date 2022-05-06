{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = "vitally",
    tags = ["hourly", "vitally"]
) }}

with active_contract_stats as (
    select
        ca.client_id as profile_id,
        'client' as user_type,
        ca.count_total_contracts_active,
        ca.count_eor_contracts_active,
        ca.count_milestone_contracts_active,
        ca.count_fixed_contracts_active,
        ca.count_payg_contracts_active,
        ca.count_active_shielded_contracts as count_shielded_contracts_active
    from {{ ref('fact_client_activity') }} ca
    where 
        to_char(ca.day, 'YYYY-MM') = to_char(current_timestamp(), 'YYYY-MM')
        and ca.is_month_last_day_or_now = 1

    union all
    select
        ca.contractor_id,
        'contractor' as user_type,
        ca.count_total_contracts_active,
        ca.count_eor_contracts_active,
        ca.count_milestone_contracts_active,
        ca.count_fixed_contracts_active,
        ca.count_payg_contracts_active,
        ca.count_active_shielded_contracts as count_shielded_contracts_active
    from {{ ref('fact_contractor_activity') }} ca
    where 
        to_char(ca.day, 'YYYY-MM') = to_char(current_timestamp(), 'YYYY-MM')
        and ca.is_month_last_day_or_now = 1
),

other_contract_statuses as (
    select
        c.client_profile_id as profile_id,
        'client' as user_type,
        sum(iff(c.status = 'new', 1, 0)) as count_new_contracts,
        sum(iff(c.status = 'waiting_for_client_sign', 1, 0)) as count_waiting_for_client_sign_contracts,
        sum(iff(c.status = 'waiting_for_contractor_sign', 1, 0)) as count_waiting_for_contractor_sign_contracts,
        sum(iff(c.status = 'waiting_for_employee_sign', 1, 0)) as count_waiting_for_employee_sign_contracts
    from {{ ref('fact_contracts') }} c
    group by 1

    union all
    select
        c.contractor_profile_id,
        'contractor' as user_type,
        sum(iff(c.status = 'new', 1, 0)) as count_new_contracts,
        sum(iff(c.status = 'waiting_for_client_sign', 1, 0)) as count_waiting_for_client_sign_contracts,
        sum(iff(c.status = 'waiting_for_contractor_sign', 1, 0)) as count_waiting_for_contractor_sign_contracts,
        sum(iff(c.status = 'waiting_for_employee_sign', 1, 0)) as count_waiting_for_employee_sign_contracts
    from {{ ref('fact_contracts') }} c
    group by 1
),

mrr_for_active_contracts as (
    select
        fc.client_profile_id as profile_id,
        case
            when fc.contract_type_group in ('eor') then 'eor'
            when is_deel_shield = true then 'shield'
            when fc.contract_type_group in ('milestone', 'fixed', 'payg') then 'contractor'
            else 'other'
        end as pricing_group,
        'client' as user_type,
        sum(pricing_amount_usd) as pricing_amount_usd
    from {{ ref('fact_contracts') }} fc
    where fc.is_active_now = true
    group by 1, 2

    union all
    select
        coalesce(eor_c.employee_profile_id, fc.contractor_profile_id) as profile_id,
        case
            when fc.contract_type_group in ('eor') then 'eor'
            when fc.is_deel_shield = true then 'shield'
            when fc.contract_type_group in ('milestone', 'fixed', 'payg') then 'contractor'
            else 'other'
        end as pricing_group,
        'contractor' as user_type,
        sum(fc.pricing_amount_usd) as pricing_amount_usd
    from {{ ref('fact_contracts') }} fc
    left join {{ ref('fact_eor_contracts') }} eor_c
        on eor_c.contract_id = fc.contract_id
    where fc.is_active_now = true
    group by 1, 2
),

mrr_stats_per_client as (
    select
        mrr.profile_id,
        mrr.user_type,
        sum(mrr.pricing_amount_usd) as mrr,
        sum(iff(mrr.pricing_group = 'eor', mrr.pricing_amount_usd, 0)) as eor_mrr,
        sum(iff(mrr.pricing_group = 'contractor', mrr.pricing_amount_usd, 0)) as contractor_mrr,
        sum(iff(mrr.pricing_group = 'shield', mrr.pricing_amount_usd, 0)) as shield_mrr,
        sum(iff(mrr.pricing_group = 'other', mrr.pricing_amount_usd, 0)) as other_mrr
    from mrr_for_active_contracts mrr
    group by 1, 2
),

reve_stats as (
    select
        fr.profile_id,
        round(sum(fr.revenue_in_usd), 2) as total_revenue,
        round(sum(iff(rs.revenue_category = 'EOR', fr.revenue_in_usd, 0)), 2) as total_eor_revenue,
        round(sum(iff(rs.revenue_category = 'Contractor fees', fr.revenue_in_usd, 0)), 2) as total_contractor_revenue,
        round(sum(iff(rs.revenue_category = 'Deel shield', fr.revenue_in_usd, 0)), 2) as total_shield_revenue,
        round(sum(iff(rs.revenue_category not in ('EOR', 'Contractor fees', 'Deel shield'), fr.revenue_in_usd, 0)), 2) as total_other_revenue
    from 
        {{ ref('fact_revenues') }} fr
        join {{ ref('dim_revenue_stream') }} rs
            on rs.revenue_stream_id = fr.revenue_stream_id
    group by 1
),

outstanding_invoices as (
    select
        client_profile_id as profile_id,
        'client' as user_type,
        count(*) as count_outstanding_invoices,
        round(sum(amount_usd),2) as total_invoice_amount_usd_outstanding_invoices
    from {{ ref('fact_invoices') }}
    where
        status in ('pending', 'open', 'preprocessing', 'processing')
        and last_due_date::date < current_date()
    group by 1

    union all
    select
        contractor_profile_id,
        'contractor' as user_type,
        count(*) as count_outstanding_invoices,
        round(sum(amount_usd),2) as total_invoice_amount_usd_outstanding_invoices
    from {{ ref('fact_invoices') }}
    where
        status in ('pending', 'open', 'preprocessing', 'processing')
        and last_due_date::date < current_date()
    group by 1
),

users as (
    select
        profile_id,
        last_sf_contact_id,
        'client' as user_type,
        last_organization_id,
        created_at,
        email,
        domain,
        domain_type,
        name,
        country,
        last_paid_invoice,
        is_churn
    from
        {{ ref('dim_profile') }}
    where profile_type = 'client'

    union all
    select distinct
        c.contractor_profile_id as profile_id,
        null as last_sf_contact_id,
        'contractor' as user_type,
        c.organization_id,
        cl.created_at,
        cl.email,
        cl.domain,
        cl.domain_type,
        cl.name,
        cl.country,
        null as last_paid_invoice,
        null as is_churn
    from
        {{ ref('fact_contracts') }} c
        join {{ ref('dim_profile') }} cl
            on c.contractor_profile_id = cl.profile_id
            and cl.profile_type = 'contractor'
    where
        c.is_active_now = true
        and not exists (select 1 as v from {{ ref('fact_eor_contracts') }} e where e.eor_profile_id = c.contractor_profile_id)

    union all
    select distinct
        eor.employee_profile_id as profile_id,
        null as last_sf_contact_id,
        'eor' as user_type,
        client.organization_id,
        cl.created_at,
        cl.email,
        cl.domain,
        cl.domain_type,
        cl.name,
        cl.country,
        null as last_paid_invoice,
        null as is_churn
    from
        {{ ref('fact_eor_contracts') }} eor
        join {{ ref('fact_contracts') }} client
            on client.contract_id = eor.contract_id
        join {{ ref('dim_profile') }} cl
            on eor.employee_profile_id = cl.profile_id
            and cl.profile_type = 'contractor'
    where
        client.is_active_now = true
)

select
    u.profile_id,
    u.last_sf_contact_id,
    u.user_type,
    u.last_organization_id as vitally_accounts_id,
    org.name as account_name,
    u.created_at,
    u.email,
    u.domain,
    u.domain_type,
    u.name,
    u.country as country_code,
    u.last_paid_invoice,
    case
        when u.is_churn = true then 'Churned'
        when u.is_churn = false then 'Not churned'
    end as status,
    -- CONTRACT STATS - in progress
    acs.count_total_contracts_active,
    acs.count_eor_contracts_active,
    acs.count_milestone_contracts_active,
    acs.count_fixed_contracts_active,
    acs.count_payg_contracts_active,
    acs.count_shielded_contracts_active,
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
    rs.total_other_revenue,

    -- INVOICES
    i.count_outstanding_invoices,
    i.total_invoice_amount_usd_outstanding_invoices

from 
    users u
    left join {{ ref('dim_organization') }} org
        on org.organization_id = u.last_organization_id
    left join active_contract_stats acs
        on acs.profile_id = u.profile_id
        and acs.user_type = u.user_type
    left join other_contract_statuses ocs
        on ocs.profile_id = u.profile_id
        and ocs.user_type = u.user_type
    left join reve_stats rs
        on rs.profile_id = u.profile_id
    left join mrr_stats_per_client mrr
        on mrr.profile_id = u.profile_id
        and mrr.user_type = u.user_type
    left join outstanding_invoices i
        on i.profile_id = u.profile_id
        and i.user_type = u.user_type