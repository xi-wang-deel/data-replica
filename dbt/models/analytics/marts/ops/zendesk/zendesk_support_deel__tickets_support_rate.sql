-- zendesk_support_deel__tickets_support_rate

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'zendesk',
    tags = ['zendesk_support']
) }}

with chat_loads as (
    select
        tic.ticket_id as ticket_id,
        cast(date_trunc('month', tic.created_at) as date) as month,
        tic.created_at,
        tic.last_chat_load_root_cause,
        tic.root_cause_team as team_name,
        tic.via_channel as channel,
        tic.custom_domain,
        tic.domain_product_team_mapping,
        tic.program_mapping,
        zd_groups.name as group_name,
        zd_groups.group_category as group_category,
        zd_users.profile_organization_id as organization_id,
        1 as ticket_counts
    from {{ ref('zendesk_support_deel__tickets') }} as tic
        left join {{ ref('stg_zendesk_support_deel__groups') }} as zd_groups on tic.group_id = zd_groups.group_id
        left join {{ ref('int_zendesk_support_deel__users') }} as zd_users on tic.submitter_id = zd_users.user_id
    where tic.last_chat_load_root_cause not in (
        'other__internal_email', 'other__duplicate_conversation__duplicate_conversation',
        'other__random/spam__random/spam'
    )
    and tic.form_name != 'Support Internal requests'
    and tic.via_channel != 'side_conversation'
    and zd_groups.group_category = 'L1 Support'
    --and (zd_groups.name in ('Support L1', 'Norah') or tic.first_group_ever in ('Support L1', 'Norah'))
),

oshd_tickets as (
    select
        cast(date_trunc('month', oshd.created_at) as date) as month,
        sum(case when oshd.payin_oshd_tier_3 = 'Tier 3' then 1 else 0 end) as payin_oshd_tickets,
        sum(case when oshd.payin_oshd_tier = 'Tier 2' then 1 else 0 end) as payin_oshd_tier2_tickets,
        sum(case when oshd.payout_oshd_tier_3 = 'Tier 3' then 1 else 0 end) as payout_oshd_tickets,
        sum(case when oshd.payouts_contractors_oshd_tier = 'Tier 2' then 1 else 0 end) as payouts_contractors_oshd_tier2_tickets,
        sum(case when oshd.payouts_eor_gp_payouts_oshd_tier = 'Tier 2' then 1 else 0 end) as payouts_eor_gp_payouts_oshd_tier2_tickets,
        sum(case when oshd.deel_card_oshd_tier_3 = 'Tier 3' then 1 else 0 end) as deel_card_oshd_tickets,
        sum(case when oshd.deel_card_oshd_tier = 'Tier 2' then 1 else 0 end) as deel_card_oshd_tier2_tickets,
        sum(case when oshd.deel_advance_oshd_tier_3 = 'Tier 3' then 1 else 0 end) as deel_advance_oshd_tickets,
        sum(case when oshd.deel_advance_oshd_tier = 'Tier 2' then 1 else 0 end) as deel_advance_oshd_tier2_tickets,
        sum(case when oshd.deel_undefined_card_and_advance_oshd_tier_3 = 'Tier 3' then 1 else 0 end)
            as deel_undefined_card_and_advance_oshd_tier_3_tickets,
        sum(case when oshd.contracts_core_oshd_tier = 'Tier 3' then 1 else 0 end) as contracts_core_oshd_tickets,
        sum(case when oshd.contracts_core_oshd_tier = 'Tier 2' then 1 else 0 end) as contracts_core_oshd_tier2_tickets,
        sum(case when oshd.extra_oshd_tier = 'Tier 3' then 1 else 0 end) as extra_oshd_tickets,
        sum(case when oshd.extra_oshd_tier = 'Tier 2' then 1 else 0 end) as extra_oshd_tier2_tickets,
        sum(case when oshd.shield_oshd_tier = 'Tier 3' then 1 else 0 end) as shield_oshd_tickets,
        sum(case when oshd.shield_oshd_tier = 'Tier 2' then 1 else 0 end) as shield_oshd_tier2_tickets,
        sum(case when oshd.platform_oshd_tier = 'Tier 3' then 1 else 0 end) as platform_oshd_tickets,
        sum(case when oshd.platform_oshd_tier = 'Tier 2' then 1 else 0 end) as platform_oshd_tier2_tickets,
        sum(case when oshd.team_handling = 'HRIS Team' then 1 else 0 end) as hris_oshd_tickets,
        sum(case when oshd.ops_service_help_desk_subgroup = 'Employee Experience Service Desk' then 1 else 0 end) as ex_oshd_tickets,
        sum(case when oshd.ops_service_help_desk_subgroup = 'Core Operations Service Desk' then 1 else 0 end) as core_ops_oshd_tickets,
        sum(
            case
                when
                    oshd.ops_service_help_desk_subgroup = 'TechOps - Product Bug Reporting & Technical Operations Request'
                    and oshd.issue_type = 'TechOps - EOR'
                    then 1
                else 0
            end
        ) as eor_tech_ops_oshd_tickets,
        sum(case when oshd.onboarding_oshd_tier = 'Tier 3' then 1 else 0 end) as onboarding_oshd_tickets,
        sum(case when oshd.onboarding_oshd_tier = 'Tier 2' then 1 else 0 end) as onboarding_oshd_tier2_tickets,
        sum(case when oshd.integrations_oshd_tier = 'Tier 3' then 1 else 0 end) as integrations_oshd_tickets,
        sum(case when oshd.integrations_oshd_tier = 'Tier 2' then 1 else 0 end) as integrations_oshd_tier2_tickets,
        sum(case when oshd.api_oshd_tier = 'Tier 3' then 1 else 0 end) as api_oshd_tickets,
        sum(case when oshd.api_oshd_tier = 'Tier 2' then 1 else 0 end) as api_oshd_tier2_tickets,
        sum(case when oshd.eor_oshd_tier = 'Tier 3' then 1 else 0 end) as eor_oshd_tickets,
        sum(case when oshd.eor_oshd_tier = 'Tier 2' then 1 else 0 end) as eor_oshd_tier2_tickets,
        sum(case when oshd.documents_oshd_tier = 'Tier 3' then 1 else 0 end) as documents_oshd_tickets,
        sum(case when oshd.documents_oshd_tier = 'Tier 2' then 1 else 0 end) as documents_oshd_tier2_tickets,
        sum(case when oshd.verification_oshd_tier = 'Tier 3' then 1 else 0 end) as verification_oshd_tickets,
        sum(case when oshd.verification_oshd_tier = 'Tier 2' then 1 else 0 end) as verification_oshd_tier2_tickets
    from {{ ref('fact_jira_issues') }} as oshd
    where oshd.project_key = 'OSHD'
    group by 1
),

intsd_tickets as (
    select
        cast(date_trunc('month', intsd.created_at) as date) as month,
        sum(case when intsd.integrations_oshd_tier = 'Tier 3' then 1 else 0 end) as integrations_intsd_tickets,
        sum(case when intsd.integrations_oshd_tier = 'Tier 2' then 1 else 0 end) as integrations_intsd_tier2_tickets
    from {{ ref('fact_jira_issues') }} as intsd
    where intsd.project_key = 'INTSD'
    group by 1
),

contractor_invoices_paid_at as (
    select
        date_trunc('day', paid_at) as date,
        contract_id,
        count(*) as count_total_invoices_paid_at
    from {{ ref('int_child_invoices') }}
    where
        is_paid = true
        and contractor_profile_id is not null
        and type not in ('REFUND_STATEMENT', 'CREDIT_NOTE')
    group by 1, 2
    order by 1, 2
),


active_contracts as (
    select
        date_trunc('month', aca.date) as month,
        count(distinct aca.contract_id) as count_total_contracts_active,
        count(distinct case when aca.contract_type_main = 'ic' then aca.contract_oid end) as count_contractor_contracts_active,
        count(distinct case when aca.contract_type_main = 'eor' then aca.contract_oid end) as count_eor_contracts_active,
        count(distinct case when aca.contract_type_main = 'gp' then aca.contract_oid end) as count_gp_contracts_active,
        count(distinct case when aca.contract_type_main = 'ic' and aca.is_shielded then aca.contract_oid end) as count_shielded_contracts_active,
        count(distinct case when fc.eor_has_work_visa = true then aca.contract_oid end) as count_total_contracts_active_w_work_visa,
        count(distinct case when aca.contract_type_main = 'eor' and fc.eor_has_work_visa = true then aca.contract_oid end)
            as count_eor_contracts_active_w_work_visa,
        count(distinct case when fc.has_benefits = true then aca.contract_oid end) as count_active_contracts_with_benefits
    from {{ ref('int_contract_activity_daily') }} as aca
        inner join {{ ref('int_contracts') }} as fc
            on aca.contract_oid = fc.contract_oid
    where
        aca.is_month_last_day_or_now = 1
        and aca.is_active_on_date = true
    group by 1
    order by 1 desc
),

active_clients as (
    select
        date_trunc('month', date) as month,
        count(distinct client_profile_id) as total_active_clients
    from {{ ref('int_contract_activity_daily') }}
    where is_active_on_date = true
    group by 1
),

active_contractors as (
    select
        date_trunc('month', aca.date) as month,
        count(distinct case when i.count_total_invoices_paid_at > 0 then aca.contract_id end) as total_active_payable_contractors,
        count(distinct aca.contract_id) as total_active_contractors
    from {{ ref('int_contract_activity_daily') }} as aca
        left join contractor_invoices_paid_at as i
            on
                aca.contract_id = i.contract_id
                and aca.date = i.date
    where
        aca.contract_type_main = 'ic'
        and aca.is_active_on_date = true
    group by 1
),

active_card_users as (   -- same definition as in Looker dash 36 for Unique Active Users : Users who made an approved tx in the last 12 months
    select
        date_trunc('month', fc.transaction_at) as month,
        count(distinct fc.contractor_id) as total_distinct_card_users
    from {{ ref('fact_cards') }} as fc
    where
        (
            (
                (fc.transaction_at) >= ((dateadd('month', -11, date_trunc('month', current_date()))))
                and (fc.transaction_at) < ((dateadd('month', 12, dateadd('month', -11, date_trunc('month', current_date())))))
            )
        )
    group by 1
    having
        coalesce(sum(
            case
                when (fc.type) = 'pos_tx' and (fc.status) = 'approved' then (fc.account_amount)
                else 0
            end
        ), 0) > 0
    order by 1 desc
),

card_tickets_ever_escalated_to as ( -- CTE for Fintech card users - they wanna check deel cards zd tickets ever escalated to these teams
    select
        date_trunc('month', jcl.field_updated_at) as month,
        sum(
            case
                when (jcl.field_value_name in ('Technical Operations Team', 'Technical Operations Team', 'Payments Engineering Team')) then 1 else 0
            end
        ) as zd_cards_escalated,
        sum(case when (jcl.field_value_name = 'Technical Operations Team') then 1 else 0 end) as zd_cards_escalated_to_techops,
        sum(case when (jcl.field_value_name = 'FinTech Operations Team') then 1 else 0 end) as zd_cards_escalated_to_fintech,
        sum(case when (jcl.field_value_name = 'Payments Engineering Team') then 1 else 0 end) as zd_cards_escalated_to_payments_eng
    from {{ ref('fact_jira_issues') }} as ji
        left join {{ ref('int_zendesk_support_deel__jira_links') }} as jl
            on ji.issue_id = jl.jira_issue_id
        left join {{ ref('base_jira_deel__field_history') }} as jcl
            on ji.issue_id = jcl.issue_id
    where
        ji.issue_type = 'FinTech - Deel Card'
        and jl.ticket_id is not null
    group by 1
    order by 1 desc
),

eor_adjustments as (

    select

        date_trunc('month', er.created_at) as month,
        count(er.adjustment_request_id) as adjustment_count,
        count(distinct case when er.payroll_report_column_system_name = 'EXPENSE' then er.adjustment_request_id end) as expense_count

    from {{ ref('eor_adjustment_requests') }} as er
    where
        er.recurring_adjustment_request_id is null --remove recurring adjustments
        and er.expensify_id is null --remove expensify expenses
        and er.adjuster_type != 'EOR' --remove expenses added by HRX
        and er.fixed_adjustment_id is null --remove fixed adjustments added in contract creation
    group by 1

),

eor_terminations as (

    select

        date_trunc('month', et.created_at) as month,
        count(et.termination_id) as count_total_terminations,
        count(case when et.type = 'TERMINATION' then et.termination_id end) as count_regular_terminations,
        count(case when et.type = 'RESIGNATION' then et.termination_id end) as count_resignations

    from {{ ref('eor_termination_flows') }} as et
    where
        et.status != 'CANCELLED'
        and et.cancelled_at is null
    group by 1
    order by 1
),

final as (

    select
    -- IDs
        {{ dbt_utils.generate_surrogate_key(['b.ticket_id', 'b.organization_id']) }} as pk,
        b.ticket_id,
        b.organization_id,

        -- Strings
        b.team_name,
        b.group_name,
        b.group_category,
        b.channel,
        b.custom_domain,
        b.domain_product_team_mapping,
        b.program_mapping,
        b.last_chat_load_root_cause,

        -- Numerics
        b.ticket_counts,
        a.count_total_contracts_active,
        a.count_eor_contracts_active,
        a.count_gp_contracts_active,
        a.count_contractor_contracts_active,
        a.count_shielded_contracts_active,
        a.count_total_contracts_active_w_work_visa,
        a.count_eor_contracts_active_w_work_visa,
        a.count_active_contracts_with_benefits,
        c.total_active_clients,
        d.total_active_contractors,
        d.total_active_payable_contractors,
        ea.adjustment_count,
        ea.expense_count,
        f.count_total_terminations,
        f.count_regular_terminations,
        f.count_resignations,
        --e.payments_oshd_tickets,
        --e.payments_oshd_tier2_tickets,
        e.payin_oshd_tickets,
        e.payin_oshd_tier2_tickets,
        e.payout_oshd_tickets,
        e.payouts_contractors_oshd_tier2_tickets,
        e.payouts_eor_gp_payouts_oshd_tier2_tickets,
        e.deel_card_oshd_tickets,
        e.deel_card_oshd_tier2_tickets,
        e.deel_advance_oshd_tickets,
        e.deel_advance_oshd_tier2_tickets,
        e.deel_undefined_card_and_advance_oshd_tier_3_tickets,
        e.eor_oshd_tickets,
        e.eor_oshd_tier2_tickets,
        e.verification_oshd_tickets,
        e.verification_oshd_tier2_tickets,
        e.documents_oshd_tickets,
        e.documents_oshd_tier2_tickets,
        e.contracts_core_oshd_tickets,
        e.contracts_core_oshd_tier2_tickets,
        e.shield_oshd_tickets,
        e.shield_oshd_tier2_tickets,
        e.platform_oshd_tickets,
        e.platform_oshd_tier2_tickets,
        e.hris_oshd_tickets,
        e.onboarding_oshd_tickets,
        e.onboarding_oshd_tier2_tickets,
        (e.integrations_oshd_tickets + coalesce(it.integrations_intsd_tickets, 0)) as integrations_oshd_tickets,
        (e.integrations_oshd_tier2_tickets + coalesce(it.integrations_intsd_tier2_tickets, 0)) as integrations_oshd_tier2_tickets,
        e.api_oshd_tickets,
        e.api_oshd_tier2_tickets,
        e.extra_oshd_tickets,
        e.extra_oshd_tier2_tickets,
        e.ex_oshd_tickets,
        e.core_ops_oshd_tickets,
        e.eor_tech_ops_oshd_tickets,
        ac.total_distinct_card_users,
        cee.zd_cards_escalated,
        cee.zd_cards_escalated_to_techops,
        cee.zd_cards_escalated_to_fintech,
        cee.zd_cards_escalated_to_payments_eng,

        -- Booleans

        -- Dates
        b.month,
        b.created_at

    -- Timestamps


    -- Semi-structured data

    from
        active_contracts as a
        left join chat_loads as b
            on a.month = b.month
        left join active_clients as c
            on a.month = c.month
        left join active_contractors as d
            on a.month = d.month
        left join oshd_tickets as e
            on a.month = e.month
        left join intsd_tickets as it
            on a.month = it.month
        left join active_card_users as ac
            on a.month = ac.month
        left join card_tickets_ever_escalated_to as cee
            on a.month = cee.month
        left join eor_terminations as f
            on a.month = f.month
        left join eor_adjustments as ea
            on a.month = ea.month
    where b.ticket_id is not null
)

select *
from
    final
