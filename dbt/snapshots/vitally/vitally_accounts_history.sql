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
        sum(count_waiting_for_employee_sign_contracts) as count_waiting_for_employee_sign_contracts
    from {{ ref('vitally_users') }} vu
    where user_type = 'client'
    group by 1
),

invoice_report_organization as (
    select *
    from {{ ref('invoice_report_organization') }}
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
        fr.organization_id,
        sum(fr.mrr_in_usd) as mrr,
        sum(iff(fc.contract_type in ('eor', 'employee'), fr.mrr_in_usd, 0)) as eor_mrr,
        sum(iff(fc.contract_type in ('payg_milestones', 'ongoing_time_based', 'pay_as_you_go_time_based', 'payg_tasks'), fr.mrr_in_usd, 0)) as contractor_mrr,
        sum(iff(fc.contract_type not in ('eor', 'employee',
                                         'payg_milestones', 'ongoing_time_based', 'pay_as_you_go_time_based', 'payg_tasks',
                                         'global_payroll', 'gp_client_agreement')
                and fc.is_shielded = false and fr.revenue_stream_id != 5, fr.mrr_in_usd, 0)) as other_mrr,
        sum(iff(fc.contract_type not in ('eor', 'employee',
                                         'payg_milestones', 'ongoing_time_based', 'pay_as_you_go_time_based', 'payg_tasks',
                                         'global_payroll', 'gp_client_agreement')
                and (fc.is_shielded = false or fr.revenue_stream_id = 5), fr.mrr_in_usd, 0)) as shield_mrr

    from {{ ref('fact_revenues') }} fr
    join {{ ref('fact_contracts') }} fc
        on fc.contract_id = fr.contract_id
    where to_char(fr.revenue_date, 'YYYY-MM') = to_char(current_date() - interval '1 month', 'YYYY-MM') -- MRR for the last completed month
    group by 1
),

current_revenue_stats as ( -- pull in latest month for running total revenues
    select *
    from {{ ref('organization_revenues_monthly') }}
    where is_latest_month = true
),

previous_month_revenue_comparison as ( -- pull in previous month for comparison revenue values
    select *
    from {{ ref('organization_revenues_monthly') }}
    where month_date = date_trunc(month, current_date) - interval '1 Month'
),

last_month_active_contracts as ( -- cte for grabbing the contract active from the last day of the previous month / will be used to compare to current value on maind table
    select
        fca.organization_id,
        sum(fca.count_total_contracts_active) as prev_contracts_active
    from {{ ref('fact_client_activity') }} fca
    where
        fca.day = (date_trunc(month, current_date) - interval '1 day')
        and exists (select 1 from {{ ref('vitally_users') }} where profile_id = fca.client_id and vitally_accounts_id = fca.organization_id)
    group by 1
),

latest_paid_contracts_input as ( -- input for paid contracts - using invoice and paid timestamp to count distinct contracts
    select
        bt.organization_id,
        datediff(month, date_trunc(month, bi.paid_at), date_trunc(month, current_date)) as month_num, -- used to create PIVOT
        count(distinct bi.contract_id) as count_contracts_paid
    from {{ ref('base_invoices') }} bi
        join {{ ref('base_team') }} bt
            on bt.team_id = bi.team_id
    where bi.is_paid = true
        and bi.type = 'PAYMENT'
        and bi.contract_id > 0
        and bi.amount_usd > 0
        and month_num in (0,1) -- filters for current and previous month
    group by 1,2
),

latest_paid_contracts_comparison as (
    select
        organization_id,
        current_contracts_paid, -- pulled from PIVOT - count contracts in current month
        previous_contracts_paid, -- count contracts in previous month
        ifnull(current_contracts_paid,0) - previous_contracts_paid as latest_paid_contracts_diff,
        round((ifnull(current_contracts_paid,0) - previous_contracts_paid) / nullif(previous_contracts_paid,0),2) as latest_paid_contracts_change
    from
        latest_paid_contracts_input
        pivot(sum(count_contracts_paid) for month_num in (0, 1))
          as p (organization_id, current_contracts_paid, previous_contracts_paid)
),

current_payg_no_work_submitted as (
    select
        organization_id,
        count(distinct contract_id) as count_payg_contracts_no_work
    from {{ ref('fact_contracts') }}
    where
        has_work_submitted_payg = false
        and is_active_now = true
    group by 1
),

pts_contracts as ( -- pull in pts table and aggregate per org by contract type
    select
        organization_id,
        pts_target_first_payment_date,
        avg(pts_target_active_contracts) as pts_target_active_contracts,
        count(iff(is_pts_complete = true, contract_id, null)) as pts_target_active_contracts_complete_total,
        sum(iff(is_pts_complete = true and is_shielded = false and contract_type_group = 'eor', 1, 0)) as pts_target_active_contracts_complete_eor,
        sum(iff(is_pts_complete = true and is_shielded = true, 1, 0)) as pts_target_active_contracts_complete_shield,
        sum(iff(is_pts_complete = true and is_shielded = false and contract_type_group = 'payg', 1, 0)) as pts_target_active_contracts_complete_payg,
        sum(iff(is_pts_complete = true and is_shielded = false and contract_type_group = 'milestone', 1, 0)) as pts_target_active_contracts_complete_milestone,
        sum(iff(is_pts_complete = true and is_shielded = false and contract_type_group = 'fixed', 1, 0)) as pts_target_active_contracts_complete_fixed,
        sum(iff(is_pts_complete = true and is_shielded = false and contract_type_group not in ('fixed', 'milestone', 'payg', 'eor'), 1, 0)) as pts_target_active_contracts_complete_other
    from {{ ref('int_pts_contracts') }}
    group by 1, 2
),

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
       po.last_saas_revenue_date,
       case
           when po.is_churn = true then 'Churned'
           when po.is_churn = false then 'Not churned'
       end as status,
       pmrc.latest_saas_revenue_change as latest_saas_change,
       pmrc.latest_revenue_change as latest_total_rev_change,
       round((ifnull(cs.count_total_contracts_active,0) - ifnull(lmac.prev_contracts_active,0)) / nullif(lmac.prev_contracts_active,0),2) as latest_active_contracts_change,
       lpcc.latest_paid_contracts_change,
       lpcc.latest_paid_contracts_diff,

       -- PTS Sections
       pts.pts_target_first_payment_date,
       case
           when coalesce(pts.pts_target_active_contracts_complete_total, 0) >= pts.pts_target_active_contracts then true
           when coalesce(pts.pts_target_active_contracts_complete_total, 0) < pts.pts_target_active_contracts then false
       end as pts_target_achieved,
       pts.pts_target_active_contracts,
       pts.pts_target_active_contracts_complete_total,
       pts.pts_target_active_contracts_complete_eor,
       pts.pts_target_active_contracts_complete_shield,
       pts.pts_target_active_contracts_complete_payg,
       pts.pts_target_active_contracts_complete_milestone,
       pts.pts_target_active_contracts_complete_fixed,
       pts.pts_target_active_contracts_complete_other,
       round(coalesce(pts.pts_target_active_contracts_complete_total, 0) / nullif(pts.pts_target_active_contracts,0),2) as pts_pct_achieved,

       -- CONTRACT STATS
       nws.count_payg_contracts_no_work,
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
       iro.min_eor_overdue_start as min_eor_outstanding_start,
       datediff(day, iro.min_eor_overdue_start::date, current_date) as count_days_eor_outstanding,
       iro.count_eor_overdue_invoices as count_eor_outstanding_invoices,
       iro.usd_amount_eor_overdue_invoices as total_invoice_amount_usd_eor_outstanding_invoices,
       iro.min_overdue_start as min_outstanding_start,
       datediff(day, iro.min_overdue_start::date, current_date) as count_days_outstanding,
       iro.count_overdue_invoices as count_outstanding_invoices,
       iro.usd_amount_overdue_invoices as total_invoice_amount_usd_outstanding_invoices,
       iro.min_pending_start,
       datediff(day, iro.min_pending_start::date, current_date) as count_days_pending,
       iro.count_pending_invoices,
       iro.usd_amount_pending_invoices,
       iro.min_processing_start,
       datediff(day, iro.min_processing_start::date, current_date) as count_days_processing,
       iro.count_processing_invoices,
       iro.usd_amount_processing_invoices,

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
       round(cmrs.total_revenue_in_usd, 2) as total_revenue,
       round(cmrs.total_eor_revenue_in_usd, 2) as total_eor_revenue,
       round(cmrs.total_contractor_revenue_in_usd, 2) as total_contractor_revenue,
       round(cmrs.total_saas_revenue_in_usd, 2) as total_saas_revenue,
       round(cmrs.total_shield_revenue_in_usd, 2) as total_shield_revenue,
       round(cmrs.total_other_revenue_in_usd, 2) as total_other_revenue,
       null::timestamp as deleted_at

from 
    {{ ref('dim_organization') }} po
    left join clients_stats cs
        on cs.vitally_accounts_id = po.organization_id
    left join current_revenue_stats cmrs
        on cmrs.organization_id = po.organization_id
    left join previous_month_revenue_comparison pmrc
        on pmrc.organization_id = po.organization_id
    left join last_month_active_contracts lmac
        on lmac.organization_id = po.organization_id
    left join latest_paid_contracts_comparison lpcc
        on lpcc.organization_id = po.organization_id
    left join invoice_report_organization iro
        on iro.organization_id = po.organization_id
    left join contracts_req_sign crs
        on crs.organization_id = po.organization_id
    left join amends_req_sign ars
        on ars.organization_id = po.organization_id
    left join mrr
        on mrr.organization_id = po.organization_id
    left join pts_contracts pts
        on pts.organization_id = po.organization_id
    left join integrations_list il
        on il.organization_id = po.organization_id
    left join current_payg_no_work_submitted nws
        on nws.organization_id = po.organization_id


{% endsnapshot %}