{% snapshot vitally_accounts_history %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'dbt_vitally',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    unique_key = 'organization_id',
    strategy = 'check',
    check_cols = 'all',
    post_hook = ["delete from {{this}} where dbt_valid_to < date_trunc(hour, current_timestamp) - interval '24 hour'",
                "update {{ this }} t set t.deleted_at = current_timestamp where t.deleted_at is null and not exists (select 1 from {{ ref('dim_organization') }} o where o.organization_id = t.organization_id)"
                ]
  )
}}

-- Note: The post hook in the model configuration will filter to only keep current records or changes with the last 3 hours.

-- Description: snapshot for vitally aggregation. This is used to feed all active records to the vitally outbound integrations.
-- We create snapshots for the ability to track field changes. This timestamp is used to create an incremental refresh within vitally.

with clients_stats as (
    select
        vu.vitally_accounts_id,
        -- last login timestamp
        max(last_login) as last_login,
            -- use aggregate from users since a client can belong to multiple accounts, the dim_profile table only contains a single organization per client
            -- we have to aggregate from users currently to have the output align on the account level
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
        sum(count_waiting_for_employee_sign_contracts) as count_waiting_for_employee_sign_contracts,
        -- invoices (min and max of max of status change tracking)
        min(min_processing_start) as min_processing_start,
        max(count_days_processing) as count_days_processing,
        min(min_pending_start) as min_pending_start,
        max(count_days_pending) as count_days_pending
    from {{ ref('vitally_users') }} vu
    where user_type = 'client'
    group by 1
),

outstanding_invoices_input as (
    select distinct -- distinct as we can have many payment cycles for one invoice, we just need to have one to count and sum the amount in the nest subquery
        dt.organization_id,
        inv.eor_team_id,
        inv.invoice_id,
        inv.amount_usd
    from {{ ref('fact_invoices') }} inv
        join {{ ref('dim_team') }} dt
            on dt.team_id = inv.team_id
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
        organization_id,
        'client' as user_type,
        count(distinct(case when eor_team_id is not null then invoice_id end)) as count_eor_outstanding_invoices,
        count(*) as count_outstanding_invoices,
        round(sum(amount_usd),2) as total_invoice_amount_usd_outstanding_invoices
    from outstanding_invoices_input
    group by 1
),

pending_invoices_input as (
    select distinct
        dt.organization_id,
        fi.invoice_id,
        fi.amount_usd
    from {{ ref('fact_invoices') }} fi
        join {{ ref('dim_team') }} dt
            on dt.team_id = fi.team_id
        left join {{ ref('fact_invoices_payment_cycles') }} ipc
            on ipc.invoice_id = fi.invoice_id
        left join {{ ref('fact_payment_cycle') }} pc
            on pc.payment_cycle_id = ipc.payment_cycle_id
    where
        fi.status = 'pending'
        and fi.amount_usd != 0
        and fi.contract_id > 0
        and (pc.payment_cycle_id is null or pc.status not in ('overdue', 'deleted', 'completed')) -- https://letsdeel.slack.com/archives/C03LEJESRH8/p1656947827657219?thread_ts=1656617584.493999&cid=C03LEJESRH8
        and fi.client_profile_id != 94040
),

pending_invoices as (
    select
        organization_id,
        'client' as user_type,
        count(*) as count_pending_invoices,
        round(sum(fi.amount_usd),2) as usd_amount_pending_invoices
    from pending_invoices_input fi
    group by 1
),

processing_invoices as (
    select
        dt.organization_id,
        'client' as user_type,
        count(*) as count_processing_invoices,
        round(sum(fi.amount_usd),2) as usd_amount_processing_invoices
    from {{ ref('fact_invoices') }} fi
        join {{ ref('dim_team') }} dt
            on dt.team_id = fi.team_id
    where
        fi.status = 'processing'
        and fi.amount_usd != 0
        and fi.contract_id > 0
        and fi.client_profile_id != 94040
    group by 1
),

contracts_req_sign as (
    select
        organization_id,
        count(distinct contract_oid) as count_contracts_req_sign,
        array_agg(distinct contract_oid) as contracts_req_sign
    from {{ ref('fact_contracts') }}
    where is_shielded = true
        and status = 'waiting_for_client_sign'
    group by 1
),

amends_req_sign as (
    select
        organization_id,
        count(distinct contract_oid) as count_amends_req_sign,
        array_agg(distinct contract_oid) as amends_req_sign
    from {{ ref('fact_contracts') }}
    where is_shielded = true
        and status = 'in_progress'
        and has_pending_ws = true
    group by 1
),

mrr as (
    select
        m.organization_id,
        sum(m.mrr) as mrr,
        sum(iff(m.pricing_group = 'eor', m.mrr, 0)) as eor_mrr,
        sum(iff(m.pricing_group = 'contractor', m.mrr, 0)) as contractor_mrr,
        sum(iff(m.pricing_group = 'shield', m.mrr, 0)) as shield_mrr,
        sum(iff(m.pricing_group = 'other', m.mrr, 0)) as other_mrr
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
),

previous_saas_revenues as (
    select
        cr.organization_id,
        cr.analysed_month,
        sum(cr.current_revenue) as current_revenue
    from {{ ref('churn_and_retention_2mth_org_level') }} cr
    where
        cr.analysed_month in (date_trunc(month, current_date) - interval '1 months', date_trunc(month, current_date) - interval '2 months')
    group by 1, 2
),

prev_saas_change as (
    select
        organization_id,
        analysed_month,
        current_revenue as latest_revenue,
        lag(current_revenue, 1) over (partition by organization_id order by analysed_month) as previous_revenue
    from previous_saas_revenues
),

last_month_active_contracts as (
    select
        fca.organization_id,
        sum(fca.count_total_contracts_active) as prev_contracts_active
    from {{ ref('fact_client_activity') }} fca
    where
        fca.day = (date_trunc(month, current_date) - interval '1 day')
        and exists (select 1 from {{ ref('vitally_users') }} where profile_id = fca.client_id and vitally_accounts_id = fca.organization_id)
    group by 1
),

-- Section for PTS metric - time to adoption.
active_contract_history as (
    select distinct
        fch.contract_id,
        fch.contract_type
    from {{ ref('fact_contract_history') }} fch-- using fact_contract_history as this is currently used in MRR calc
        left join {{ ref('dim_organization') }} o
            on o.organization_id = fch.organization_id
    where fch.is_active = true
        and fch.date = o.pts_target_first_payment_date::date
),

active_contracts_with_service_payment as (
    -- This cte joins on the active contract history to return the count of active contracts with a service payment
    -- We check if the service payment is prior to the pts target date (pulled from salesforce input)
    select
        dt.organization_id,
        count(distinct ins.contract_id) as count_active_contracts_pts
    from {{ ref('base_invoices') }} ins
        join active_contract_history ach
            on ach.contract_id = ins.contract_id
        join {{ ref('dim_team') }} dt
            on dt.team_id = ins.team_id
        join {{ ref('dim_organization') }} o
            on o.organization_id = dt.organization_id
    where ins.is_paid = true
        and ins.type = 'PAYMENT'
        and ins.paid_at::date <= o.pts_target_first_payment_date::date
    group by 1
),
-- END pts section

integrations_list as (
    select
        organization_id,
        listagg(distinct type || '-' || status,', ') as integrations
    from {{ ref('base_integrations') }}
    group by 1
)

select
       po.organization_id,
       po.account_id as sf_account_id,
       'https://admin.deel.network/organizations/' || po.organization_id || '/overview' as admin_link,
       cs.last_login,
       po.created_date,
       po.first_payment_date,
       po.last_payment_date,
       po.name,
       po.domain,
       po.billing_country_code,
       po.has_early_invoice_processing,
       il.integrations,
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
       round(coalesce(psc.latest_revenue - psc.previous_revenue, 0) / nullif(psc.previous_revenue,0),2) as latest_saas_change,
       round((ifnull(cs.count_total_contracts_active,0) - ifnull(lmac.prev_contracts_active,0)) / nullif(lmac.prev_contracts_active,0),2) as latest_active_contracts_change,
       -- PTS Dimensions
       po.pts_target_first_payment_date,
       case
           when coalesce(acwsp.count_active_contracts_pts, 0) >= po.pts_target_active_contracts then true
           when coalesce(acwsp.count_active_contracts_pts, 0) < po.pts_target_active_contracts then false
       end as pts_target_achieved,
       -- PTS STATS
       po.pts_target_active_contracts,
       case when po.pts_target_first_payment_date is not null then coalesce(acwsp.count_active_contracts_pts, 0) end as pts_target_active_contracts_complete,
       round((coalesce(acwsp.count_active_contracts_pts, 0) / nullif(po.pts_target_active_contracts,0) * 100),0) || '%' as pts_percent_achieved, -- no ability to present percent in vitally frontend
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

       -- INVOICES
       cs.min_pending_start,
       cs.count_days_pending,
       pi.count_pending_invoices,
       pi.usd_amount_pending_invoices,
       cs.min_processing_start,
       cs.count_days_processing,
       pri.count_processing_invoices,
       pri.usd_amount_processing_invoices,
       oi.count_outstanding_invoices,
       oi.total_invoice_amount_usd_outstanding_invoices,

       -- Pending Signature
       ars.count_amends_req_sign,
       ars.amends_req_sign,
       crs.count_contracts_req_sign,
       crs.contracts_req_sign,

       -- MRR
       coalesce(mrr.mrr, 0) as mrr,
       coalesce(mrr.eor_mrr, 0) as eor_mrr,
       coalesce(mrr.contractor_mrr, 0) as contractor_mrr,
       coalesce(mrr.shield_mrr, 0) as shield_mrr,
       coalesce(mrr.other_mrr, 0) as other_mrr,

       -- METRICS FROM REVENUE
       rs.total_revenue,
       rs.total_eor_revenue,
       rs.total_contractor_revenue,
       rs.total_shield_revenue,
       rs.total_other_revenue,
       null::timestamp as deleted_at

from 
    {{ ref('dim_organization') }} po
    left join clients_stats cs
        on cs.vitally_accounts_id = po.organization_id
    left join reve_stats rs
        on rs.organization_id = po.organization_id
    left join prev_saas_change psc
        on psc.organization_id = po.organization_id
        and psc.analysed_month = date_trunc(month, current_date) - interval '1 months'
    left join last_month_active_contracts lmac
        on lmac.organization_id = po.organization_id
    left join outstanding_invoices oi
        on oi.organization_id = po.organization_id
    left join pending_invoices pi
        on pi.organization_id = po.organization_id
    left join processing_invoices pri
        on pri.organization_id = po.organization_id
    left join contracts_req_sign crs
        on crs.organization_id = po.organization_id
    left join amends_req_sign ars
        on ars.organization_id = po.organization_id
    left join mrr
        on mrr.organization_id = po.organization_id
    left join active_contracts_with_service_payment acwsp
        on acwsp.organization_id = po.organization_id
    left join integrations_list il
        on il.organization_id = po.organization_id

{% endsnapshot %}