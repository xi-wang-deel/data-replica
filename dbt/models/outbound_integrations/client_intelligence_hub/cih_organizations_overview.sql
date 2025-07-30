-- cih_organizations_overview

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'client_intelligence_hub',
    tags = ['client_intelligence_hub']
) }}

with client_intelligence_account as (
    select *
    from {{ ref('int_client_intelligence_account') }}
),

organizations_last_month_revenue as (
    select
        organization_id,
        round(sum(committed_recurring_revenue)) as committed_recurring_revenue,
        round(sum(net_activated_recurring_revenue_estimate)) as net_activated_recurring_revenue,
        round(sum(gross_activated_recurring_revenue_estimate)) as gross_activated_recurring_revenue
    from {{ ref('rpt_order_form_revenue_comparison_monthly') }}
    where reporting_month = date_trunc(month, current_date) - interval '1 month'
    group by organization_id
),

of_end_month as (
    -- last committed revenue month per order form, i.e. the ending month of the order form
    -- TODO: move logic upstream to order form models
    select
        organization_id,
        coalesce(opportunity_id, prepaid_contract_id) as identifier, -- not all order forms have an opp id, and we can use contract_id as fallback
        max(committed_revenue_end_month) as order_form_revenue_end_month
    from {{ ref('rpt_order_form_line_items') }}
    where
        is_recurring
        and committed_revenue_end_month >= date_trunc(month, current_date)
    group by organization_id, identifier
),

organizations_next_of_end_month as (
    -- month of each org's next expiring order form
    select
        organization_id,
        min(order_form_revenue_end_month) as next_committed_revenue_end_month
    from of_end_month
    group by organization_id
),

organizations_prepaid_contracts_in_scope as (
    select
        li.organization_id,
        li.prepaid_contract_id
    from organizations_next_of_end_month as em
        inner join {{ ref('rpt_order_form_line_items') }} as li
            on
                em.organization_id = li.organization_id
                and em.next_committed_revenue_end_month = li.committed_revenue_end_month
    group by li.organization_id, li.prepaid_contract_id
),

invoices as (
    {{ dbt_utils.union_relations([
        ref('int_child_invoices'),
        ref('int_payment_statements')
    ]) }}
),

organizations_invoices_amount as (
    select
        p.organization_id,
        sum(iff(fi.due_date < current_date, fi.amount_usd, 0)) as due_dbc_amount_usd
    from organizations_prepaid_contracts_in_scope as p
        left join {{ ref('stg_deel_public__prepaid_billing_client_contracts') }} as cc
            on p.prepaid_contract_id = cc.prepaid_billing_client_contract_id
        left join {{ ref('prepaid_billing_periods') }} as bp
            on cc.prepaid_billing_client_contract_id = bp.prepaid_billing_client_contract_id
        left join invoices as fi on bp.invoice_id = fi.invoice_id
    group by p.organization_id
),

organizations_current_order_form_infos as (
    select
        em.organization_id,
        listagg(distinct upper(li.primary_product_code), ', ') as next_expiring_order_form_product_list,
        round(sum(li.committed_monthly_recurring_revenue)) as ending_mrr,
        booland_agg(coalesce(cc.has_auto_renewal, true)) as has_auto_renewal,
        min(cc.auto_renewal_opt_out_date) as min_auto_renewal_opt_out_date,
        case
            when booland_agg(cc.prepaid_billing_client_contract_id is null) then 'unsynced'
            when booland_agg(coalesce(cc.has_auto_renewal, true)) = false then 'no auto renewal'
            when min_auto_renewal_opt_out_date < current_date
                then 'no opt out'
            when min_auto_renewal_opt_out_date >= current_date
                then datediff(day, current_date, min_auto_renewal_opt_out_date) || ' days remaining'
        end as auto_renewal_opt_out_status
    from organizations_next_of_end_month as em
        inner join {{ ref('rpt_order_form_line_items') }} as li
            on
                em.organization_id = li.organization_id
                and em.next_committed_revenue_end_month = li.committed_revenue_end_month
        left join {{ ref('stg_deel_public__prepaid_billing_client_contracts') }} as cc
            on
                li.prepaid_contract_id = cc.prepaid_billing_client_contract_id
                and cc.status in ('ACTIVE', 'NOT_STARTED', 'COMPLETED')
    where li.committed_recurring_revenue > 0
    group by em.organization_id
),

final as (
    select
        cia.organization_id,
        cia.account_name as organization_name,
        concat('https://logclearbit.com/', replace(cia.website, 'https://', '')) as organization_logo,
        cia.account_owner_name as account_owner,
        cia.csm_name as csm,
        concat('https://deel.lightning.force.com/', cia.account_id) as salesforce_link,
        cia.website,
        concat('https://admin.deel.network/organizations/', cia.organization_id, '/overview') as admin_link,
        cia.linkedin_url,
        olmr.net_activated_recurring_revenue,
        olmr.gross_activated_recurring_revenue,
        olmr.committed_recurring_revenue,
        cia.overdue_amount_usd,
        cia.pbc_balance_usd,
        cia.pending_not_overdue_usd,
        cia.pbc_balance_usd + cia.overdue_amount_usd + cia.pending_not_overdue_usd as remaining_performance_obligation_usd,
        date_trunc(month, onoem.next_committed_revenue_end_month + interval '1 month')::date as renewal_month,
        cia.renewal_status,
        ocofi.ending_mrr,
        ocofi.has_auto_renewal,
        ocofi.next_expiring_order_form_product_list,
        ocofi.min_auto_renewal_opt_out_date as auto_renewal_opt_out_date,
        ocofi.auto_renewal_opt_out_status,
        oia.due_dbc_amount_usd,
        cia.last_gong_call_link,
        cia.last_gong_call_start_date,
        cia.last_gong_call_participants,
        cia.last_gong_call_spotlight_brief,
        cia.last_gong_call_spotlight_next_steps,
        cia.is_golden_organization,
        cia.golden_deel_threshold,
        cia.golden_deel_points,
        cia.activities_json,
        cia.total_escalations,
        cia.open_escalations,
        cia.closed_escalations

    from client_intelligence_account as cia
        left join organizations_last_month_revenue as olmr
            on cia.organization_id = olmr.organization_id
        left join organizations_invoices_amount as oia
            on cia.organization_id = oia.organization_id
        left join organizations_next_of_end_month as onoem
            on cia.organization_id = onoem.organization_id
        left join organizations_current_order_form_infos as ocofi
            on cia.organization_id = ocofi.organization_id

    where cia.organization_id is not null
)

select *
from final
