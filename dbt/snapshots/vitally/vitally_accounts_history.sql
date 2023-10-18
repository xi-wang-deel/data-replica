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
            max(last_login) as last_login,
            sum(count_new_contracts) as count_new_contracts,
            sum(count_waiting_for_client_sign_contracts) as count_waiting_for_client_sign_contracts,
            sum(count_waiting_for_contractor_sign_contracts) as count_waiting_for_contractor_sign_contracts,
            sum(count_waiting_for_employee_sign_contracts) as count_waiting_for_employee_sign_contracts
        from {{ ref('vitally_users') }} as vu
        where user_type = 'client'
        group by 1
    ),

    contract_activity as (
        select
            aca.organization_id,
            count(distinct aca.contract_id) as count_total_contracts_active,
            count(distinct case when aca.contract_type_group = 'milestone' then aca.contract_oid end) as count_milestone_contracts_active,
            count(distinct case when aca.contract_type_group = 'fixed' then aca.contract_oid end) as count_fixed_contracts_active,
            count(distinct case when aca.contract_type_group = 'payg' then aca.contract_oid end) as count_payg_contracts_active,
            count(distinct case when aca.contract_type_main = 'eor' then aca.contract_oid end) as count_eor_contracts_active,
            count(distinct case when aca.contract_type_main = 'ic' and aca.is_shielded then aca.contract_oid end) as count_shielded_contracts_active
        from {{ ref('all_contracts_activity') }} as aca
        where
            to_char(aca.date, 'YYYY-MM') = to_char(current_timestamp(), 'YYYY-MM')
            and aca.is_month_last_day_or_now = 1
        group by 1
    ),

    number_of_products as ( -- pull in number of active distinct products from client_stats cte
        select
            organization_id,
            (case when count_eor_contracts_active > 0 then 1 else 0 end)
            + (case when count_milestone_contracts_active > 0 then 1 else 0 end)
            + (case when count_fixed_contracts_active > 0 then 1 else 0 end)
            + (case when count_payg_contracts_active > 0 then 1 else 0 end)
            + (case when count_shielded_contracts_active > 0 then 1 else 0 end) as count_of_distinct_products_active
        from contract_activity
    ),

    client_ratings as ( -- pull in the organisation's csat ratings
        select
            vu.vitally_accounts_id,
            avg(case when cs.rating = 'good' then 1 else 0 end) as positive_csat_ratings,
            sum(case when cs.rating = 'good' and cs.category in ('client', 'profile_client') then 1 else 0 end)
            / nullif(sum(case when cs.category in ('client', 'profile_client') then 1 else 0 end), 0) as client_positive_csat_ratings
        from
            {{ ref('fact_csat_ratings') }} as cs
            left join {{ ref('vitally_users') }} as vu
                on cs.profile_id = vu.profile_id
        group by 1
    ),

    invoice_report_organization as (
        select *
        from {{ ref('int_invoice_report_organization') }}
    ),

    contracts_req_sign as (
        select
            organization_id,
            count(distinct contract_oid) as count_contracts_req_sign,
            array_agg(distinct contract_oid) as contracts_req_sign
        from {{ ref('fact_contracts') }}
        where
            is_shielded = true
            and status = 'waiting_for_client_sign'
        group by 1
    ),

    amends_req_sign as (
        select
            organization_id,
            count(distinct contract_oid) as count_amends_req_sign,
            array_agg(distinct contract_oid) as amends_req_sign
        from {{ ref('fact_contracts') }}
        where
            is_shielded = true
            and status = 'in_progress'
            and has_pending_ws = true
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

    previous_3_month_revenue_comparison as ( -- pull in previous 3 month for comparison revenue values
        select
            month_date,
            organization_id,
            saas_revenue_in_usd as saas_revenue_previous_3months
        from {{ ref('organization_revenues_monthly') }}
        where month_date = date_trunc(month, current_date) - interval '3 Month'
    ),

    previous_6_month_revenue_comparison as ( -- pull in previous 6 month for comparison revenue values
        select
            month_date,
            organization_id,
            saas_revenue_in_usd as saas_revenue_previous_6months
        from {{ ref('organization_revenues_monthly') }}
        where month_date = date_trunc(month, current_date) - interval '6 Month'
    ),

    -- cte for grabbing the contract active from the last day of the previous month / will be used to compare to current value on maind table
    last_month_active_contracts as (
        select
            aca.organization_id,
            count(distinct aca.contract_id) as prev_contracts_active
        from {{ ref('all_contracts_activity') }} as aca
        where
            aca.date = (date_trunc(month, current_date) - interval '1 day')
            and exists (
                select 1
                from {{ ref('vitally_users') }} as vu
                where vu.profile_id = aca.client_profile_id and vu.vitally_accounts_id = aca.organization_id
            )
        group by 1
    ),

    last_6_month_active_contracts as ( -- cte for grabbing the total number of active contracts created in the past 6 completed months
        select
            organization_id,
            count(distinct contract_oid) as count_total_six_month_created_contracts_active
        from {{ ref('fact_contracts') }}
        where
            is_contract_currently_active_now = true
            and created_at between date_trunc(month, current_date) - interval '6 Month' and date_trunc(month, current_date) - interval '1 day'
            and effective_date between date_trunc(month, current_date) - interval '6 Month' and date_trunc(month, current_date) - interval '1 day'
        group by 1
    ),

    latest_paid_contracts_input as ( -- input for paid contracts - using invoice and paid timestamp to count distinct contracts
        select
            bt.organization_id,
            datediff(month, date_trunc(month, bi.paid_at), date_trunc(month, current_date)) as month_num, -- used to create PIVOT
            count(distinct bi.contract_id) as count_contracts_paid
        from {{ ref('base_invoices') }} as bi
            inner join {{ ref('base_team') }} as bt
                on bi.team_id = bt.team_id
        where
            bi.is_paid = true
            and bi.type = 'PAYMENT'
            and bi.contract_id > 0
            and bi.amount_usd > 0
            and month_num in (0, 1) -- filters for current and previous month
        group by 1, 2
    ),

    latest_paid_contracts_comparison as (
        select
            organization_id,
            current_contracts_paid, -- pulled from PIVOT - count contracts in current month
            previous_contracts_paid, -- count contracts in previous month
            coalesce(current_contracts_paid, 0) - previous_contracts_paid as latest_paid_contracts_diff,
            round((coalesce(current_contracts_paid, 0) - previous_contracts_paid) / nullif(previous_contracts_paid, 0), 2)
                as latest_paid_contracts_change
        from
            latest_paid_contracts_input
            pivot (sum(count_contracts_paid) for month_num in (0, 1))
                as p (organization_id, current_contracts_paid, previous_contracts_paid)
    ),

    current_payg_no_work_submitted as (
        select
            organization_id,
            count(distinct contract_id) as count_payg_contracts_no_work
        from {{ ref('fact_contracts') }}
        where
            has_work_submitted_payg = false
            and is_contract_currently_active_now = true
        group by 1
    ),

    pts_contracts as ( -- pull in pts table and aggregate per org by contract type
        select
            organization_id,
            pts_target_first_payment_date,
            avg(pts_target_active_contracts) as pts_target_active_contracts,
            count(iff(is_pts_complete = true, contract_id, null)) as pts_target_active_contracts_complete_total,
            sum(iff(is_pts_complete = true and is_shielded = false and contract_type_group = 'eor', 1, 0))
                as pts_target_active_contracts_complete_eor,
            sum(iff(is_pts_complete = true and is_shielded = true, 1, 0)) as pts_target_active_contracts_complete_shield,
            sum(iff(is_pts_complete = true and is_shielded = false and contract_type_group = 'payg', 1, 0))
                as pts_target_active_contracts_complete_payg,
            sum(iff(is_pts_complete = true and is_shielded = false and contract_type_group = 'milestone', 1, 0))
                as pts_target_active_contracts_complete_milestone,
            sum(iff(is_pts_complete = true and is_shielded = false and contract_type_group = 'fixed', 1, 0))
                as pts_target_active_contracts_complete_fixed,
            sum(iff(is_pts_complete = true and is_shielded = false and contract_type_group not in ('fixed', 'milestone', 'payg', 'eor'), 1, 0))
                as pts_target_active_contracts_complete_other
        from {{ ref('pts_contracts') }}
        group by 1, 2
    ),

    integrations_list as ( --latest active integration status per org
        select
            organization_id,
            listagg(distinct type || '-' || status, ', ') as integrations
        from {{ ref('fact_integrations_activity') }}
        where date = current_date()
        group by 1
    ),

    ic_addressable_terminations as (
        select
            organization_id,
            count(distinct contract_id) as count_ic_addressable_terminations
        from {{ ref('int_contract_terminations') }}
        where
            termination_reason_id in (11, 12)
            and contract_type_group in ('milestone', 'payg', 'fixed')
            and created_at::date = current_date() - interval '1 day'
        group by 1
    ),

    organization_countries_eor as (
        select *
        from {{ ref('eph_organization_countries_eor') }}
    ),

    organization_onboarding as (
        select
            organization_id,
            onboarding_completed_datetime as onboarding_check_list_completed_at
        from {{ ref('fact_signup_and_onboarding_organizations') }}
    ),

    rolling_eor_terminations as (
        select
            c.organization_id,
            count(distinct c.contract_id) as count_eor_terminations_requested_last30d
        from
            {{ ref('fact_eor_contracts') }} as ec
            left join {{ ref('fact_contracts') }} as c
                on ec.contract_id = c.contract_id
            inner join {{ ref('eor_termination_flows') }} as etf
                on
                    ec.eor_contract_id = etf.eor_contract_id
                    and etf.status != 'CANCELLED'
                    and etf.cancelled_at is null
        where etf.created_at::date >= current_date - interval '30 days'
        group by 1
    ),

    rolling_ic_terminations as (
        select
            c.organization_id,
            count(distinct iff(c.is_shielded = false, c.contract_id, null)) as count_ic_terminations_requested_last30d,
            count(distinct iff(c.is_shielded = true, c.contract_id, null)) as count_shield_terminations_requested_last30d
        from {{ ref('fact_contracts') }} as c
            inner join {{ ref('int_contract_terminations') }} as ct
                on c.contract_id = ct.contract_id
        where ct.created_at >= current_date - interval '30 days'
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
        po.org_age_in_months,
        po.name,
        po.domain,
        po.billing_country_code,
        po.has_early_invoice_processing,
        po.is_auto_billing_enabled,
        il.integrations,
        po.min_integration_date as first_integration_date,
        po.max_discount_ic_end_at as discount_ic_end_date,
        po.source,
        po.company_segment,
        po.owner_id as sf_account_owner_id,
        po.account_owner as sf_account_owner,
        po.account_owner_email as sf_account_owner_email,
        po.csm_id as sf_csm_id,
        po.csm as sf_csm,
        po.csm_email as sf_csm_email,
        po.financial_poc_full_name,
        po.financial_poc_email,
        po.engage_billing_status,
        po.netx_days_until_payment_due,
        oo.onboarding_check_list_completed_at,
        -- CSAT
        csat.positive_csat_ratings,
        csat.client_positive_csat_ratings,

        -- CHURN
        po.last_saas_revenue_date,
        case
            when po.is_churn = true then 'Churned'
            when po.is_churn = false then 'Not churned'
        end as status,
        pmrc.latest_saas_revenue_change as latest_saas_change,
        pmrc.latest_revenue_change as latest_total_rev_change,
        round((coalesce(ca.count_total_contracts_active, 0) - coalesce(lmac.prev_contracts_active, 0)) / nullif(lmac.prev_contracts_active, 0), 2)
            as latest_active_contracts_change,
        lpcc.latest_paid_contracts_change,
        lpcc.latest_paid_contracts_diff,
        po.max_churn_month as last_churn_month,
        po.churn_predicted_probability,
        po.churn_predicted_at,

        -- Tickets sentiment
        po.average_ticket_sentiment,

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
        round(coalesce(pts.pts_target_active_contracts_complete_total, 0) / nullif(pts.pts_target_active_contracts, 0), 2) as pts_pct_achieved,

        -- CONTRACT STATS
        nws.count_payg_contracts_no_work,
        iat.count_ic_addressable_terminations,
        nop.count_of_distinct_products_active,
        ca.count_total_contracts_active,
        lsmac.count_total_six_month_created_contracts_active,
        ca.count_eor_contracts_active,
        ca.count_milestone_contracts_active,
        ca.count_fixed_contracts_active,
        ca.count_payg_contracts_active,
        ca.count_shielded_contracts_active,
        cs.count_new_contracts,
        cs.count_waiting_for_client_sign_contracts,
        cs.count_waiting_for_contractor_sign_contracts,
        cs.count_waiting_for_employee_sign_contracts,

        oec.count_countries_five_eor,
        oec.count_countries_three_eor,

        coalesce(ret.count_eor_terminations_requested_last30d, 0) as count_eor_terminations_requested_last30d,
        coalesce(rit.count_ic_terminations_requested_last30d, 0) as count_ic_terminations_requested_last30d,
        coalesce(rit.count_shield_terminations_requested_last30d, 0) as count_shield_terminations_requested_last30d,
        coalesce(count_eor_terminations_requested_last30d, 0)
        + coalesce(count_ic_terminations_requested_last30d, 0)
        + coalesce(count_shield_terminations_requested_last30d, 0) as count_total_terminations_requested_last30d,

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
        coalesce(round(pmrc.mrr_in_usd, 2), 0) as mrr,
        coalesce(round(pmrc.eor_mrr_in_usd, 2), 0) as eor_mrr,
        coalesce(round(pmrc.fixed_mrr_in_usd + pmrc.milestone_mrr_in_usd + pmrc.payg_mrr_in_usd, 2), 0) as contractor_mrr,
        coalesce(round(pmrc.shield_mrr_in_usd, 2), 0) as shield_mrr,
        coalesce(round(pmrc.other_mrr_in_usd, 2), 0) as other_mrr,

        -- METRICS FROM REVENUE
        round(pmrc.revenue_in_usd, 2) as last_month_revenue,
        round(pmrc.saas_revenue_in_usd, 2) as last_month_saas_revenue,
        round(pmrc.saas_revenue_in_usd - pmrc3.saas_revenue_previous_3months, 2) as latest_saas_revenue_3month_diff,
        round((pmrc.saas_revenue_in_usd - pmrc3.saas_revenue_previous_3months) / nullif(pmrc3.saas_revenue_previous_3months, 0), 2)
            as latest_saas_revenue_3month_change,
        round(pmrc.saas_revenue_in_usd - pmrc6.saas_revenue_previous_6months, 2) as latest_saas_revenue_6month_diff,
        round((pmrc.saas_revenue_in_usd - pmrc6.saas_revenue_previous_6months) / nullif(pmrc6.saas_revenue_previous_6months, 0), 2)
            as latest_saas_revenue_6month_change,
        round(pmrc.non_saas_revenue_in_usd, 2) as last_month_non_saas_revenue,


        round(cmrs.total_revenue_in_usd, 2) as total_revenue,
        round(cmrs.total_eor_revenue_in_usd, 2) as total_eor_revenue,
        round(cmrs.total_contractor_revenue_in_usd, 2) as total_contractor_revenue,
        round(cmrs.total_saas_revenue_in_usd, 2) as total_saas_revenue,
        round(cmrs.total_shield_revenue_in_usd, 2) as total_shield_revenue,
        round(cmrs.total_other_revenue_in_usd, 2) as total_other_revenue,

        round(pmrc.arr_in_usd, 2) as total_arr,
        round(pmrc.saas_arr_in_usd, 2) as total_saas_arr,
        round(pmrc.non_saas_arr_in_usd, 2) as total_non_saas_arr,

        null::timestamp as deleted_at

    from
        {{ ref('dim_organization') }} as po
        left join clients_stats as cs
            on po.organization_id = cs.vitally_accounts_id
        left join contract_activity as ca
            on po.organization_id = ca.organization_id
        left join number_of_products as nop
            on po.organization_id = nop.organization_id
        left join current_revenue_stats as cmrs
            on po.organization_id = cmrs.organization_id
        left join previous_month_revenue_comparison as pmrc
            on po.organization_id = pmrc.organization_id
        left join previous_3_month_revenue_comparison as pmrc3
            on po.organization_id = pmrc3.organization_id
        left join previous_6_month_revenue_comparison as pmrc6
            on po.organization_id = pmrc6.organization_id
        left join last_month_active_contracts as lmac
            on po.organization_id = lmac.organization_id
        left join last_6_month_active_contracts as lsmac
            on po.organization_id = lsmac.organization_id
        left join latest_paid_contracts_comparison as lpcc
            on po.organization_id = lpcc.organization_id
        left join invoice_report_organization as iro
            on po.organization_id = iro.organization_id
        left join contracts_req_sign as crs
            on po.organization_id = crs.organization_id
        left join amends_req_sign as ars
            on po.organization_id = ars.organization_id
        left join pts_contracts as pts
            on po.organization_id = pts.organization_id
        left join integrations_list as il
            on po.organization_id = il.organization_id
        left join current_payg_no_work_submitted as nws
            on po.organization_id = nws.organization_id
        left join ic_addressable_terminations as iat
            on po.organization_id = iat.organization_id
        left join organization_countries_eor as oec
            on po.organization_id = oec.organization_id
        left join organization_onboarding as oo
            on po.organization_id = oo.organization_id
        left join rolling_eor_terminations as ret
            on po.organization_id = ret.organization_id
        left join rolling_ic_terminations as rit
            on po.organization_id = rit.organization_id
        left join client_ratings as csat
            on po.organization_id = csat.vitally_accounts_id

{% endsnapshot %}
