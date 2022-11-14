{% snapshot vitally_users_history %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'dbt_vitally',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    unique_key = 'user_key',
    strategy = 'check',
    check_cols = 'all',
    post_hook = ["delete from {{this}} where dbt_valid_to < date_trunc(hour, current_timestamp) - interval '24 hour'",
                "update {{ this }} t set t.deleted_at = current_timestamp where t.deleted_at is null and not exists (select 1 from {{ ref('dim_profile') }} o where o.profile_id = t.profile_id)",
                "update {{ this }} t set t.deleted_at = current_timestamp where t.deleted_at is null and t.vitally_accounts_id is not null and not exists (select 1 from {{ ref('dim_organization') }} o where o.organization_id = t.vitally_accounts_id)"
                ]  )
}}

-- Note: The post hook in the model configuration will filter to only keep current records or changes with the last 3 hours.

-- Description: snapshot for vitally aggregation. This is used to feed all active records to the vitally outbound integrations.
-- We create snapshots for the ability to track field changes. This timestamp is used to create an incremental refresh within vitally.

with active_contract_stats as (
    select
        ca.client_id as profile_id,
        ca.organization_id,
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
        ca.organization_id,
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
        c.organization_id,
        'client' as user_type,
        sum(iff(c.status = 'new', 1, 0)) as count_new_contracts,
        sum(iff(c.status = 'waiting_for_client_sign', 1, 0)) as count_waiting_for_client_sign_contracts,
        sum(iff(c.status = 'waiting_for_contractor_sign', 1, 0)) as count_waiting_for_contractor_sign_contracts,
        sum(iff(c.status = 'waiting_for_employee_sign', 1, 0)) as count_waiting_for_employee_sign_contracts
    from {{ ref('fact_contracts') }} c
    group by 1, 2

    union all
    select
        c.contractor_profile_id,
        c.organization_id,
        'contractor' as user_type,
        sum(iff(c.status = 'new', 1, 0)) as count_new_contracts,
        sum(iff(c.status = 'waiting_for_client_sign', 1, 0)) as count_waiting_for_client_sign_contracts,
        sum(iff(c.status = 'waiting_for_contractor_sign', 1, 0)) as count_waiting_for_contractor_sign_contracts,
        sum(iff(c.status = 'waiting_for_employee_sign', 1, 0)) as count_waiting_for_employee_sign_contracts
    from {{ ref('fact_contracts') }} c
    group by 1, 2
),

profile_mrr as (
    select
        fr.profile_id,
        case
            when fc.contract_type in ('eor', 'employee') then 'eor'
            when fc.is_shielded or fr.revenue_stream_id = 5 then 'shield'
            when fc.contract_type in ('payg_milestones') then 'milestone'
            when fc.contract_type in ('ongoing_time_based') then 'fixed'
            when fc.contract_type in ('pay_as_you_go_time_based', 'payg_tasks') then 'payg'
            when fc.contract_type in ('global_payroll', 'gp_client_agreement') then 'gp'
            else 'other'
        end as pricing_group,
        fr.organization_id,
        'client' as user_type,
        sum(fr.mrr_in_usd) as mrr
    from {{ ref('fact_revenues') }} fr
    join {{ ref('fact_contracts') }} fc
        on fc.contract_id = fr.contract_id
    where to_char(fr.revenue_date, 'YYYY-MM') = to_char(current_date() - interval '1 month', 'YYYY-MM') -- MRR for the last completed month
    group by 1, 2, 3

),

mrr_per_client as (
    select
        profile_id,
        user_type,
        organization_id,
        sum(mrr) as mrr,
        sum(iff(pricing_group = 'eor', mrr, 0)) as eor_mrr,
        sum(iff(pricing_group = 'contractor', mrr, 0)) as contractor_mrr,
        sum(iff(pricing_group = 'shield', mrr, 0)) as shield_mrr,
        sum(iff(pricing_group = 'other', mrr, 0)) as other_mrr
    from profile_mrr
    group by 1, 2, 3
),

current_revenue_stats as ( -- pull in latest month for running total revenues
    select *
    from {{ ref('client_revenues_monthly') }}
    where is_latest_month = true
),

invoice_report_profile as (
    select *
    from {{ ref('invoice_report_profile') }}
),

cs_csat_typeform_profile_latest as (
    select *
    from {{ ref('cs_csat_typeform_profile_latest') }}
),

users as (
    select
        p.profile_id,
        p.last_sf_contact_id,
        p.profile_type as user_type,
        ifnull(m.organization_id, p.last_organization_id) as organization_id,
        p.created_at,
        p.email,
        p.domain,
        p.domain_type,
        p.name,
        p.country,
        p.last_paid_invoice,
        p.last_saas_revenue_date,
        p.is_churn,
        p.last_login,
        true as is_active
    from
        {{ ref('dim_profile') }} p
        left join {{ ref('base_profile_organization_mapping') }} m -- This could be an inner join to remove internal orgs
            on p.profile_id = m.profile_id
            and p.profile_type = m.profile_type
    where p.profile_type = 'client'

    union all
    select
        p.profile_id,
        p.last_sf_contact_id,
        p.profile_type as user_type,
        m.organization_id,
        p.created_at,
        p.email,
        p.domain,
        p.domain_type,
        p.name,
        p.country,
        null as last_paid_invoice,
        null as last_saas_revenue_date,
        null as is_churn,
        null as last_login,
        boolor_agg(iff(exists (select 1 from {{ ref('fact_contracts') }} where is_active_now = true and contract_id = m.contract_id),true,false)) as is_active

    from
        {{ ref('dim_profile') }} p
        left join {{ ref('base_profile_organization_contract_mapping') }} m -- This could be an inner join to remove internal orgs
            on p.profile_id = m.profile_id
            and p.profile_type = m.profile_type
    where
        p.profile_type = 'contractor'
        and not exists (select 1 from {{ ref('fact_eor_contracts') }} fec left join {{ ref('dim_eors') }} eor on fec.eor_id = eor.eor_id where eor.eor_profile_id = p.profile_id)
    group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14

    union all
    select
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
        null as last_saas_revenue_date,
        null as is_churn,
        null as last_login,
        boolor_agg(client.is_active_now) as is_active
    from
        {{ ref('fact_eor_contracts') }} eor
        join {{ ref('fact_contracts') }} client
            on client.contract_id = eor.contract_id
        join {{ ref('dim_profile') }} cl
            on eor.employee_profile_id = cl.profile_id
            and cl.profile_type = 'contractor'
    group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14
)

select
    {{ dbt_utils.surrogate_key(['u.profile_id','u.organization_id','u.user_type']) }} as user_key,
    u.profile_id,
    u.last_sf_contact_id,
    u.user_type,
    u.organization_id as vitally_accounts_id,
    org.name as account_name,
    u.created_at,
    u.email,
    u.domain,
    u.domain_type,
    u.name,
    u.country as country_code,
    u.last_paid_invoice,
    u.last_saas_revenue_date,
    case
        when u.is_churn = true then 'Churned'
        when u.is_churn = false then 'Not churned'
    end as status,
    u.last_login,

    -- CSAT TYPEFORM
    cctpl.csm_rating,
    cctpl.obm_rating,
    cctpl.oboarding_rating,
    cctpl.team_rating,
    cctpl.platform_rating,
    cctpl.last_csm_csat_submitted_at,
    cctpl.last_obm_csat_submitted_at,
    cctpl.last_scale_csat_submitted_at,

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
    coalesce(mrr.mrr, 0) as mrr,
    coalesce(mrr.eor_mrr, 0) as eor_mrr,
    coalesce(mrr.contractor_mrr, 0) as contractor_mrr,
    coalesce(mrr.shield_mrr, 0) as shield_mrr,
    coalesce(mrr.other_mrr, 0) as other_mrr,

    round(cmrs.total_revenue_in_usd, 2) as total_revenue,
    round(cmrs.total_eor_revenue_in_usd, 2) as total_eor_revenue,
    round(cmrs.total_contractor_revenue_in_usd, 2) as total_contractor_revenue,
    round(cmrs.total_shield_revenue_in_usd, 2) as total_shield_revenue,
    round(cmrs.total_other_revenue_in_usd, 2) as total_other_revenue,

    -- INVOICES
    irp.min_eor_overdue_start as min_eor_outstanding_start,
    datediff(day, irp.min_eor_overdue_start::date, current_date) as count_days_eor_outstanding,
    irp.count_eor_overdue_invoices as count_eor_outstanding_invoices,
    irp.usd_amount_eor_overdue_invoices as total_invoice_amount_usd_eor_outstanding_invoices,
    irp.min_overdue_start as min_outstanding_start,
    datediff(day, irp.min_overdue_start::date, current_date) as count_days_outstanding,
    irp.count_overdue_invoices as count_outstanding_invoices,
    irp.usd_amount_overdue_invoices as total_invoice_amount_usd_outstanding_invoices,
    irp.min_pending_start,
    datediff(day, irp.min_pending_start::date, current_date) as count_days_pending,
    irp.count_pending_invoices,
    irp.usd_amount_pending_invoices,
    irp.min_processing_start,
    datediff(day, irp.min_processing_start::date, current_date) as count_days_processing,
    irp.count_processing_invoices,
    irp.usd_amount_processing_invoices,
    u.is_active,
    null::timestamp as deleted_at

from
    users u
    left join {{ ref('dim_organization') }} org
        on org.organization_id = u.organization_id
    left join {{ ref('base_profile_organization_mapping') }} bpom
        on bpom.profile_id = u.profile_id
        and bpom.organization_id = u.organization_id
        and bpom.profile_type = 'client'
    left join active_contract_stats acs
        on acs.profile_id = u.profile_id
        and acs.user_type = u.user_type
        and acs.organization_id = u.organization_id
    left join other_contract_statuses ocs
        on ocs.profile_id = u.profile_id
        and ocs.user_type = u.user_type
        and ocs.organization_id = u.organization_id
    left join current_revenue_stats cmrs
        on cmrs.profile_id = u.profile_id
        and cmrs.organization_id = u.organization_id
    left join mrr_per_client mrr
        on mrr.profile_id = u.profile_id
        and mrr.user_type = u.user_type
        and mrr.organization_id = u.organization_id
    left join invoice_report_profile irp
        on irp.profile_id = u.profile_id
        and irp.organization_id = u.organization_id
        and u.user_type = 'client'
    left join cs_csat_typeform_profile_latest cctpl
        on cctpl.profile_id = u.profile_id
        and cctpl.organization_id = u.organization_id

{% endsnapshot %}