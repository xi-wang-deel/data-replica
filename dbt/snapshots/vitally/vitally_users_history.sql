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
        client_profile_id as profile_id,
        pricing_group,
        organization_id,
        'client' as user_type,
        sum(mrr) as mrr
    from {{ ref('fact_mrr') }}
    where month = date_trunc(month, current_date)
    group by 1, 2, 3

    union all
    select
        contractor_profile_id as profile_id,
        pricing_group,
        organization_id,
        'contractor' as user_type,
        sum(mrr) as mrr
    from {{ ref('fact_mrr') }}
    where month = date_trunc(month, current_date)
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

reve_stats as (
    select
        fr.profile_id,
        fr.organization_id,
        round(sum(fr.revenue_in_usd), 2) as total_revenue,
        round(sum(iff(rs.revenue_category = 'EOR', fr.revenue_in_usd, 0)), 2) as total_eor_revenue,
        round(sum(iff(rs.revenue_category = 'Contractor fees', fr.revenue_in_usd, 0)), 2) as total_contractor_revenue,
        round(sum(iff(rs.revenue_category = 'Deel shield', fr.revenue_in_usd, 0)), 2) as total_shield_revenue,
        round(sum(iff(rs.revenue_category not in ('EOR', 'Contractor fees', 'Deel shield'), fr.revenue_in_usd, 0)), 2) as total_other_revenue
    from
        {{ ref('fact_revenues') }} fr
        join {{ ref('dim_revenue_stream') }} rs
            on rs.revenue_stream_id = fr.revenue_stream_id
    group by 1, 2
),

outstanding_invoices_input as (
    select distinct -- distinct as we can have many payment cycles for one invoice, we just need to have one to count and sum the amount in the nest subquery
        tp.profile_id,
        inv.organization_id,
        inv.eor_team_id,
        inv.invoice_id,
        inv.amount_usd
    from {{ ref('fact_invoices') }} inv
        join {{ active_snapshot('team_profile_snapshot') }} tp
            on tp.team_id = inv.team_id
            and tp.role in ('ADMIN', 'CONTROLLER')
        join {{ ref('fact_invoices_payment_cycles') }} ipc
            on ipc.invoice_id = inv.invoice_id
        join {{ ref('fact_payment_cycle') }} pc
            on pc.payment_cycle_id = ipc.payment_cycle_id
    where
        pc.status = 'overdue' -- https://letsdeel.slack.com/archives/C03LEJESRH8/p1656947827657219?thread_ts=1656617584.493999&cid=C03LEJESRH8
        and inv.status = 'pending'
        and inv.amount_usd != 0
        and inv.client_profile_id != 94040
),

outstanding_invoices as (
    select
        profile_id,
        organization_id,
        'client' as user_type,
        count(distinct(case when eor_team_id is not null then invoice_id end)) as count_eor_outstanding_invoices,
        count(*) as count_outstanding_invoices,
        round(sum(amount_usd),2) as total_invoice_amount_usd_outstanding_invoices
    from outstanding_invoices_input
    group by 1, 2
),

earliest_pending_status as (
    -- this CTE checks the snapshot for invoices to show the first record for an invoice in the pending status
    select
        profile_id,
        invoice_id,
        status,
        dbt_valid_from
    from {{ ref('invoices_snapshot') }}
    where status = 'pending'
    and deleted_at is null
    qualify ifnull(lag(status) over (partition by invoice_id order by dbt_valid_from), '') != status
    order by 2, 1
),

client_pending_invoices_input as (
    -- prepare unique rows for pending invoices
    select distinct
        tp.profile_id,
        fi.organization_id,
        fi.invoice_id,
        fi.amount_usd
    from {{ ref('fact_invoices') }} fi
        join {{ active_snapshot('team_profile_snapshot') }} tp
            on tp.team_id = fi.team_id
            and tp.role in ('ADMIN', 'CONTROLLER')
        left join {{ ref('fact_invoices_payment_cycles') }} ipc
            on ipc.invoice_id = fi.invoice_id
        left join {{ ref('fact_payment_cycle') }} pc
            on pc.payment_cycle_id = ipc.payment_cycle_id
    where
        fi.status = 'pending'
        and fi.amount_usd != 0
        and fi.contract_id > 0
        and (pc.payment_cycle_id is null or pc.status not in ('overdue', 'deleted', 'completed')) -- https://letsdeel.slack.com/archives/C03LEJESRH8/p1656947827657219?thread_ts=1656617584.493999&cid=C03LEJESRH8
        and fi.client_profile_id != 94040 -- remove any invoice with client as internal account

),

client_pending_invoices as (
    -- this CTE utilizes the previous one to count the number of pending invoices
    -- sum the total amount for pending invoices
    -- additionally, we take the min timestamp for the previous CTE to derive the number of days since that timestamp
    select
        fi.profile_id,
        fi.organization_id,
        'client' as user_type,
        min(eps.dbt_valid_from::date) as min_pending_start,
        datediff(day, min_pending_start, current_date) as count_days_pending,
        count(*) as count_pending_invoices,
        round(sum(fi.amount_usd),2) as usd_amount_pending_invoices
    from client_pending_invoices_input fi
        left join earliest_pending_status eps
            on fi.invoice_id = eps.invoice_id
            and fi.profile_id = eps.profile_id
    group by 1, 2
),

earliest_processing_status as (
    -- this CTE checks the snapshot for invoices to show the first record for an invoice in the processing status
    select
        profile_id,
        invoice_id,
        status,
        dbt_valid_from
    from {{ ref('invoices_snapshot') }}
    where status = 'processing'
        and deleted_at is null
    qualify ifnull(lag(status) over (partition by invoice_id order by dbt_valid_from), '') != status
    order by 2,1
),

client_processing_invoices as (
    -- similar to pending, we use the previous CTE to compare timestamp to current date
    -- additionally, we count and sum the revenue for all processing invoices
    select
        tp.profile_id,
        fi.organization_id,
        'client' as user_type,
        min(eps.dbt_valid_from::date) as min_processing_start,
        datediff(day, min_processing_start, current_date) as count_days_processing,
        count(*) as count_processing_invoices,
        round(sum(fi.amount_usd),2) as usd_amount_processing_invoices
    from {{ ref('fact_invoices') }} fi
        join {{ active_snapshot('team_profile_snapshot') }} tp
            on tp.team_id = fi.team_id
--             and tp.role in ('ADMIN', 'CONTROLLER') -- only for overdue and due invoices
        left join earliest_processing_status eps
            on fi.invoice_id = eps.invoice_id
            and fi.client_profile_id = eps.profile_id
    where
        fi.status = 'processing'
        and fi.amount_usd != 0
        and fi.contract_id > 0
        and fi.client_profile_id != 94040 -- remove any invoice with client as internal account
    group by 1, 2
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
        null as is_churn,
        null as last_login,
        listagg(iff(exists (select 1 from {{ ref('fact_contracts') }} where is_active_now = true and contract_id = m.contract_id),true,false)) like '%true%' as is_active

    from
        {{ ref('dim_profile') }} p
        left join {{ ref('base_profile_organization_contract_mapping') }} m -- This could be an inner join to remove internal orgs
            on p.profile_id = m.profile_id
            and p.profile_type = m.profile_type
    where
        p.profile_type = 'contractor'
        and not exists (select 1 from {{ ref('fact_eor_contracts') }} fec left join {{ ref('dim_eors') }} eor on fec.eor_id = eor.eor_id where eor.eor_profile_id = p.profile_id)
    group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13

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
        null as is_churn,
        null as last_login,
        listagg(client.is_active_now) like '%true%' as is_active
    from
        {{ ref('fact_eor_contracts') }} eor
        join {{ ref('fact_contracts') }} client
            on client.contract_id = eor.contract_id
        join {{ ref('dim_profile') }} cl
            on eor.employee_profile_id = cl.profile_id
            and cl.profile_type = 'contractor'
    group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13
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
    case
        when u.is_churn = true then 'Churned'
        when u.is_churn = false then 'Not churned'
    end as status,
    u.last_login,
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

    rs.total_revenue,
    rs.total_eor_revenue,
    rs.total_contractor_revenue,
    rs.total_shield_revenue,
    rs.total_other_revenue,

    -- INVOICES
    i.count_eor_outstanding_invoices,
    i.count_outstanding_invoices,
    i.total_invoice_amount_usd_outstanding_invoices,
    cpi.min_pending_start,
    cpi.count_days_pending,
    cpi.count_pending_invoices,
    cpi.usd_amount_pending_invoices,
    cpri.min_processing_start,
    cpri.count_days_processing,
    cpri.count_processing_invoices,
    cpri.usd_amount_processing_invoices,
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
    left join reve_stats rs
        on rs.profile_id = u.profile_id
        and rs.organization_id = u.organization_id
    left join mrr_per_client mrr
        on mrr.profile_id = u.profile_id
        and mrr.user_type = u.user_type
        and mrr.organization_id = u.organization_id
    left join outstanding_invoices i
        on i.profile_id = u.profile_id
        and i.user_type = u.user_type
        and i.organization_id = u.organization_id
    left join client_processing_invoices cpri
        on cpri.profile_id = u.profile_id
        and cpri.user_type = u.user_type
        and cpri.organization_id = u.organization_id
    left join client_pending_invoices cpi
        on cpi.profile_id = u.profile_id
        and cpi.user_type = u.user_type
        and cpi.organization_id = u.organization_id


{% endsnapshot %}