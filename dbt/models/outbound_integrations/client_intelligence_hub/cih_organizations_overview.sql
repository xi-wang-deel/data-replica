-- cih_organizations_overview

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'client_intelligence_hub',
    tags = ['client_intelligence_hub']
) }}

with organizations as (
    select
        organization_id,
        name as organization_name,
        concat('https://logclearbit.com/', replace(website, 'https://', '')) as organization_logo,
        website,
        account_owner,
        csm,
        concat('https://deel.lightning.force.com/', account_id) as salesforce_link,
        concat('https://admin.deel.network/organizations/', organization_id, '/overview') as admin_link,
        coalesce(linkedin_url, concat('https://www.linkedin.com/search/results/all/?keywords=', replace(organization_name, ' ', '%20')))
            as linkedin_url
    from {{ ref('base_organization') }}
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

organizations_balance_transactions as (
    select
        organization_id,
        sum(amount) as pbc_balance
    from {{ ref('fact_fee_balance_transactions') }}
    where canceled_at is null
    group by organization_id
),

invoices as (
    {{ dbt_utils.union_relations([
        ref('dim_child_invoices'),
        ref('dim_payment_statements')
    ]) }}
),

organizations_pb_invoices as (
    select
        cc.organization_id,
        sum(iff(fi.status = 'pending' and fi.due_date < current_date, fi.amount_usd, 0)) as overdue_amount_usd,
        sum(iff(fi.status = 'pending' and fi.due_date >= current_date, fi.amount_usd, 0)) as pending_not_overdue_usd
    from {{ ref('prepaid_billing_client_contracts') }} as cc
        left join {{ ref('prepaid_billing_periods') }} as bp
            on cc.prepaid_billing_client_contract_id = bp.prepaid_billing_client_contract_id
        left join invoices as fi
            on bp.invoice_id = fi.invoice_id
    where cc.status in ('ACTIVE', 'COMPLETED', 'NOT_STARTED')
    group by cc.organization_id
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

organizations_won_renewals as (
    select
        sa.organization_id,
        sum(case when so.stage_name = 'Closed Won' then 1 else 0 end) as won_renewals,
        sum(case when so.stage_name not in ('Closed Won', 'Closed Lost', 'Unqualified', 'Pre-Qualification') then 1 else 0 end) as open_renewals,
        case
            when open_renewals > 0 then 'Open Renewal'
            when won_renewals > 0 then 'Won Renewal'
            else 'No Renewal'
        end as renewal_status
    from {{ ref('salesforce_opportunities') }} as so
        inner join {{ ref('salesforce_accounts') }} as sa on so.account_id = sa.account_id
    where so.opportunity_type in ('Sales Led Renewal', 'Auto-Renewal')
    group by sa.organization_id
),

organizations_current_order_form_infos as (
    select
        o.organization_id,
        listagg(distinct upper(li.primary_product_code), ', ') as list_products,
        round(sum(li.committed_monthly_recurring_revenue)) as ending_mrr,
        booland_agg(coalesce(cc.has_auto_renewal, true)) as has_auto_renewal,
        min(dateadd(day, -1 * cc.auto_renewal_opt_out_days, cc.end_date)::date) as opt_out_date,
        case
            when booland_agg(cc.prepaid_billing_client_contract_id is null) then 'unsynced'
            when booland_agg(coalesce(cc.has_auto_renewal, true)) = false then 'no auto renewal'
            when opt_out_date < current_date
                then 'no opt out'
            when opt_out_date >= current_date
                then datediff(day, current_date, opt_out_date) || ' days remaining'
        end as opt_out_status
    from organizations as o
        inner join organizations_next_of_end_month as em on o.organization_id = em.organization_id
        inner join {{ ref('rpt_order_form_line_items') }} as li
            on
                em.organization_id = li.organization_id
                and em.next_committed_revenue_end_month = li.committed_revenue_end_month
        left join {{ ref('stg_deel_public__prepaid_billing_client_contracts') }} as cc
            on
                li.prepaid_contract_id = cc.prepaid_billing_client_contract_id
                and cc.status in ('ACTIVE', 'NOT_STARTED', 'COMPLETED')
    where li.committed_recurring_revenue > 0
    group by o.organization_id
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

organizations_invoices_amount as (
    select
        p.organization_id,
        sum(iff(fi.due_date < current_date, fi.amount_usd, 0)) as total_due_amount_usd
    from organizations_prepaid_contracts_in_scope as p
        left join {{ ref('stg_deel_public__prepaid_billing_client_contracts') }} as cc
            on p.prepaid_contract_id = cc.prepaid_billing_client_contract_id
        left join {{ ref('prepaid_billing_periods') }} as bp
            on cc.prepaid_billing_client_contract_id = bp.prepaid_billing_client_contract_id
        left join invoices as fi on bp.invoice_id = fi.invoice_id
    group by p.organization_id
),

conversation_participants as (
    select
        conversation_key,
        listagg(participant_name, ', ') as participants
    from {{ ref('stg_gong_data_cloud__conversation_participants') }}
    where participant_type = 'attendee'
    group by conversation_key
),

organizations_last_call_infos as (
    select
        o.organization_id,
        concat('https://us-16794.app.gong.io/call?id=', call.conversation_id) as call_link,
        call.call_start_date,
        cp.participants as call_participants,
        call.call_spotlight_brief,
        call.call_spotlight_next_steps
    from {{ ref('stg_gong_data_cloud__conversation_contexts') }} as cc
        left join {{ ref('stg_gong_data_cloud__calls') }} as call
            on cc.conversation_key = call.conversation_key
        left join {{ ref('dim_organization') }} as o
            on cc.object_id = o.account_id
        left join conversation_participants as cp on call.conversation_key = cp.conversation_key
    where
        cc.object_type = 'account'
        and call.status = 'COMPLETED'
    qualify row_number() over (partition by o.organization_id order by call.call_start_date desc) = 1
),

organizations_golden_deel as (

    select
        organization_id,
        is_golden_organization,
        golden_threshold,
        total_points
    from {{ ref('golden_deel') }}

),

organizations_escalations as (
    select
        organization_id,
        sum(total_escalations) as total_escalations,
        sum(open_escalations) as open_escalations,
        sum(closed_escalations) as closed_escalations
    from {{ ref('fact_success_organization_monthly') }}
    group by organization_id
),

organizations_all_activities as (
    select
        date_trunc(week, a.completed_at) as completed_week,
        o.organization_id,
        coalesce(a.activity_type, 'Other') as activity_type,
        coalesce(a.activity_owner_role, 'Other') as activity_owner_role,
        count(a.activity_id) as count_activities
    from {{ ref('salesforce_activities') }} as a
        left join {{ ref('dim_organization') }} as o
            on a.account_id = o.account_id
    where
        a.is_past
        and a.account_id is not null
        and a.completed_at >= dateadd(week, -7, date_trunc(week, current_date))
    group by all
),

organizations_weekly_activities as (
    select
        organization_id,
        array_agg(object_construct(
            'type', activity_type,
            'role', activity_owner_role,
            'week', completed_week,
            'activities', to_number(count_activities, 38, 2)
        )) as activities_json
    from organizations_all_activities
    group by all
),

final as (
    select
        o.organization_id,
        o.organization_name,
        o.organization_logo,
        o.account_owner,
        o.csm,
        o.salesforce_link,
        o.website,
        o.admin_link,
        o.linkedin_url,
        olmr.net_activated_recurring_revenue,
        olmr.gross_activated_recurring_revenue,
        olmr.committed_recurring_revenue,
        opbi.overdue_amount_usd,
        obt.pbc_balance,
        opbi.pending_not_overdue_usd,
        obt.pbc_balance + opbi.overdue_amount_usd + opbi.pending_not_overdue_usd as rpo,
        date_trunc(month, onoem.next_committed_revenue_end_month + interval '1 month')::date as renewal_month,
        owr.renewal_status,
        ocofi.ending_mrr,
        ocofi.has_auto_renewal,
        ocofi.list_products,
        ocofi.opt_out_date,
        ocofi.opt_out_status,
        oia.total_due_amount_usd,
        olci.call_link,
        olci.call_start_date,
        olci.call_participants,
        olci.call_spotlight_brief,
        olci.call_spotlight_next_steps,
        ogd.is_golden_organization,
        ogd.golden_threshold,
        ogd.total_points,
        owa.activities_json,
        oe.total_escalations,
        oe.open_escalations,
        oe.closed_escalations

    from organizations as o
        left join organizations_balance_transactions as obt on o.organization_id = obt.organization_id
        left join organizations_pb_invoices as opbi on o.organization_id = opbi.organization_id
        left join organizations_last_month_revenue as olmr on o.organization_id = olmr.organization_id
        left join organizations_next_of_end_month as onoem on o.organization_id = onoem.organization_id
        left join organizations_won_renewals as owr on o.organization_id = owr.organization_id
        left join organizations_current_order_form_infos as ocofi on o.organization_id = ocofi.organization_id
        left join organizations_invoices_amount as oia on o.organization_id = oia.organization_id
        left join organizations_last_call_infos as olci on o.organization_id = olci.organization_id
        left join organizations_golden_deel as ogd on o.organization_id = ogd.organization_id
        left join organizations_escalations as oe on o.organization_id = oe.organization_id
        left join organizations_weekly_activities as owa on o.organization_id = owa.organization_id

)

select *
from final
