{{ config(
    materialized = "table",
    schema = "machine_learning",
    tags = ["ml"]
) }}

with my_series as (
    select row_number() over (order by seq4()) as month_no
    from table(generator(rowcount => 24))
),

org_series as (
    select
        org.organization_id,
        my_series.month_no
    from
        {{ active_snapshot('organizations_snapshot') }} org
        cross join my_series
),

last_invoice_paid as (
    select
        te.organization_id,
        max(i.paid_at) as last_invoice_paid_at
    from 
        {{ active_snapshot('invoices_snapshot') }} i
        left join {{ active_snapshot('teams_snapshot') }} te 
            on i.team_id = te.team_id
    where i.status = 'paid'
    group by 1
),

window_last_invoice_paid as (
    select
        te.organization_id,
        max(i.paid_at) as window_last_invoice_paid_at
    from 
        {{ active_snapshot('invoices_snapshot') }} i
        left join {{ active_snapshot('teams_snapshot') }} te 
            on i.team_id = te.team_id
        left join last_invoice_paid lip 
            on te.organization_id = lip.organization_id
    where 
        i.status = 'paid'
        and i.paid_at < least(date_trunc('month', current_date() - interval '2 month'), 
                               coalesce(last_day(lip.last_invoice_paid_at) + interval '1 day', current_date()))
    group by 1
),

contract_series as (
    select
        te.organization_id,
        date_trunc('month', c.created_at) as month,
        row_number() over (partition by te.organization_id order by month desc) as month_no,
        sum(case when c.contract_type <> 'eor' then 1 else 0 end) as total_contracts_created,
        sum(case when c.contract_type = 'eor' then 1 else 0 end) as total_eor_created
    from 
        {{ active_snapshot('contract_snapshot') }} c
        left join {{ active_snapshot('teams_snapshot') }} te 
            on c.team_id = te.team_id
        left join last_invoice_paid lip 
            on te.organization_id = lip.organization_id
    where c.created_at < least(date_trunc('month', current_date() - interval '2 month'), 
                               coalesce(last_day(lip.last_invoice_paid_at) + interval '1 day', current_date()))
    group by 1,2
),

contract_completed_series as (
    select
        te.organization_id,
        date_trunc('month', c.completed_at) as month,
        row_number() over (partition by te.organization_id order by month desc) as month_no,
        sum(case when c.contract_type <> 'eor' then 1 else 0 end) as total_contracts_completed,
        sum(case when c.contract_type = 'eor' then 1 else 0 end) as total_eor_completed
    from 
        {{ active_snapshot('contract_snapshot') }} c
        left join {{ active_snapshot('teams_snapshot') }} te 
            on c.team_id = te.team_id
        left join last_invoice_paid lip 
            on te.organization_id = lip.organization_id
    where c.completed_at < least(date_trunc('month', current_date() - interval '2 month'), 
                                 coalesce(last_day(lip.last_invoice_paid_at) + interval '1 day', current_date()))
    group by 1,2
),

transaction_series as (
    select
        te.organization_id,
        date_trunc('month', t.created_at) as month,
        row_number() over (partition by te.organization_id order by month desc) as month_no,
        sum(case when t.transaction_type = 'pay_in' then 1 else 0 end) as total_payin_transactions,
        sum(case when t.transaction_type = 'pay_out' then 1 else 0 end) as total_payout_transactions
    from
        {{ active_snapshot('transactions_snapshot') }} t
        left join {{ active_snapshot('contract_snapshot') }} c
            on c.contract_id = t.contract_id
        left join {{ active_snapshot('teams_snapshot') }} te 
            on c.team_id = te.team_id
        left join last_invoice_paid lip 
            on te.organization_id = lip.organization_id
    where t.created_at < least(date_trunc('month', current_date() - interval '2 month'), 
                               coalesce(last_day(lip.last_invoice_paid_at) + interval '1 day', current_date()))
    group by 1,2
),

invoice_series as (
    select
        te.organization_id,
        date_trunc('month', i.paid_at) as month,
        row_number() over (partition by te.organization_id order by month desc) as month_no,
        count(*) as total_invoices_paid,
        sum(i.amount / coalesce(i.currency_rates['rates'][i.currency], 1)::numeric(38,8)) as total_invoice_amount_usd,
        sum(case 
                when i.root_invoice_id is not null
                and i.contract_id > 0
                    then 1 
                else 0 
            end) as total_real_contract_invoices_paid,
        sum(case 
                when i.root_invoice_id is not null
                and i.contract_id < 0
                    then 1 
                else 0 
            end) as total_deel_invoices_paid,
        sum(case 
                when i.root_invoice_id is not null
                and i.contract_id > 0
                    then i.amount / coalesce(i.currency_rates['rates'][i.currency], 1)::numeric(38,8)
                else 0 
            end) as total_real_contract_invoice_amount_usd,
        sum(case 
                when i.root_invoice_id is not null
                and i.contract_id < 0
                    then i.amount / coalesce(i.currency_rates['rates'][i.currency], 1)::numeric(38,8)
                else 0 
            end) as total_deel_invoice_amount_usd
    from
        {{ active_snapshot('invoices_snapshot') }} i
        left join {{ active_snapshot('teams_snapshot') }} te 
            on i.team_id = te.team_id
        left join last_invoice_paid lip 
            on te.organization_id = lip.organization_id
    where 
        i.status = 'paid'
        and i.paid_at < least(date_trunc('month', current_date() - interval '2 month'), 
                              coalesce(last_day(lip.last_invoice_paid_at) + interval '1 day', current_date()))
    group by 1,2
),

revenue_series as (
    select
        te.organization_id,
        date_trunc('month', fr.revenue_date) as month,
        row_number() over (partition by te.organization_id order by month desc) as month_no,
        sum(fr.revenue_in_usd) as total_rev_usd
    from
        {{ ref('fact_revenues') }} fr
        left join {{ active_snapshot('teams_snapshot') }} te 
            on fr.team_id = te.team_id
        left join last_invoice_paid lip 
            on te.organization_id = lip.organization_id
    where fr.revenue_date < least(date_trunc('month', current_date() - interval '2 month'), 
                                  coalesce(last_day(lip.last_invoice_paid_at) + interval '1 day', current_date()))
    group by 1,2   
),

chat_ticket_series as (
    select
        te.organization_id,
        date_trunc('month', zst.created_at) as month,
        row_number() over (partition by te.organization_id order by month desc) as month_no,
        count(*) as total_chat_tickets
    from 
        {{ source('zendesk_support', 'ticket') }} zst
        left join {{ source('zendesk_support', 'user') }} zsu
            on zsu.id = zst.requester_id
        left join {{ active_snapshot('profile_snapshot') }} p
            on p.email = zsu.email
        left join {{ active_snapshot('contract_snapshot') }} c
            on coalesce(c.client_profile_id, c.contractor_profile_id) = p.profile_id
            and c.client_signed_at is not null
            and c.contractor_signed_at is not null
        left join {{ active_snapshot('teams_snapshot') }} te 
            on c.team_id = te.team_id
        left join last_invoice_paid lip 
            on te.organization_id = lip.organization_id
    where zst.created_at < least(date_trunc('month', current_date() - interval '2 month'), 
                                 coalesce(last_day(lip.last_invoice_paid_at) + interval '1 day', current_date()))
    group by 1,2   
),

custom_report_series as (
    select
        te.organization_id,
        date_trunc('month', cdr.created_at) as month,
        row_number() over (partition by te.organization_id order by month desc) as month_no,
        count(*) as total_custom_reports
    from 
        {{ active_snapshot('custom_data_reports_snapshot') }} cdr
        left join {{ active_snapshot('profile_snapshot') }} p
            on p.profile_id = cdr.profile_id
        left join {{ active_snapshot('contract_snapshot') }} c
            on coalesce(c.client_profile_id, c.contractor_profile_id) = p.profile_id
            and c.client_signed_at is not null
            and c.contractor_signed_at is not null
        left join {{ active_snapshot('teams_snapshot') }} te 
            on c.team_id = te.team_id
        left join last_invoice_paid lip 
            on te.organization_id = lip.organization_id
    where cdr.created_at < least(date_trunc('month', current_date() - interval '2 month'), 
                                coalesce(last_day(lip.last_invoice_paid_at) + interval '1 day', current_date()))
    group by 1,2   
),

custom_field_series as (
    select
        te.organization_id,
        date_trunc('month', cf.created_at) as month,
        row_number() over (partition by te.organization_id order by month desc) as month_no,
        count(*) as total_custom_fields
    from 
        {{ active_snapshot('custom_fields_snapshot') }} cf
        left join {{ active_snapshot('teams_snapshot') }} te 
            on cf.team_id = te.team_id
        left join last_invoice_paid lip 
            on te.organization_id = lip.organization_id
    where cf.created_at < least(date_trunc('month', current_date() - interval '2 month'), 
                               coalesce(last_day(lip.last_invoice_paid_at) + interval '1 day', current_date()))
    group by 1,2   
),

-- accounting_integrations_synced only at summary level
-- hr_integrations_synced only at summary level

stock_options_series as (
    select
        te.organization_id,
        date_trunc('month', eq.granted_at) as month,
        row_number() over (partition by te.organization_id order by month desc) as month_no,
        count(*) as total_options_granted
    from 
        {{ active_snapshot('equities_snapshot') }} eq
        left join {{ active_snapshot('contract_snapshot') }} c
            on c.contract_id = eq.contract_id
        left join {{ active_snapshot('teams_snapshot') }} te 
            on c.team_id = te.team_id
        left join last_invoice_paid lip 
            on te.organization_id = lip.organization_id
    where 
        eq.status = 'granted'
        and eq.granted_at < least(date_trunc('month', current_date() - interval '2 month'), 
                                 coalesce(last_day(lip.last_invoice_paid_at) + interval '1 day', current_date()))
    group by 1,2   
),

stock_options_series_created as (
    select
        te.organization_id,
        date_trunc('month', eq.created_at) as month,
        row_number() over (partition by te.organization_id order by month desc) as month_no,
        count(*) as total_options_created
    from 
        {{ active_snapshot('equities_snapshot') }} eq
        left join {{ active_snapshot('contract_snapshot') }} c
            on c.contract_id = eq.contract_id
        left join {{ active_snapshot('teams_snapshot') }} te 
            on c.team_id = te.team_id
        left join last_invoice_paid lip 
            on te.organization_id = lip.organization_id
    where 
        eq.status = 'granted'
        and eq.created_at < least(date_trunc('month', current_date() - interval '2 month'), 
                                 coalesce(last_day(lip.last_invoice_paid_at) + interval '1 day', current_date()))
    group by 1,2
),

teams_created_series as (
    select
        te.organization_id,
        date_trunc('month', te.created_at) as month,
        row_number() over (partition by te.organization_id order by month desc) as month_no,
        count(*) as total_teams_created
    from 
        {{ active_snapshot('teams_snapshot') }} te
        left join last_invoice_paid lip 
            on te.organization_id = lip.organization_id
    where te.created_at < least(date_trunc('month', current_date() - interval '2 month'), 
                                coalesce(last_day(lip.last_invoice_paid_at) + interval '1 day', current_date()))
    group by 1,2
),

profiles_created_series as (
    select
        te.organization_id,
        date_trunc('month', p.created_at) as month,
        row_number() over (partition by te.organization_id order by month desc) as month_no,
        count(*) as total_profiles_created
    from 
        {{ active_snapshot('profile_snapshot') }} p
        left join {{ active_snapshot('contract_snapshot') }} c
            on coalesce(c.client_profile_id, c.contractor_profile_id) = p.profile_id
            and c.client_signed_at is not null
            and c.contractor_signed_at is not null
        left join {{ active_snapshot('teams_snapshot') }} te 
            on c.team_id = te.team_id
        left join last_invoice_paid lip 
            on te.organization_id = lip.organization_id
    where p.created_at < least(date_trunc('month', current_date() - interval '2 month'), 
                               coalesce(last_day(lip.last_invoice_paid_at) + interval '1 day', current_date()))
    group by 1,2
),

advances_series as (
    select
        te.organization_id,
        date_trunc('month', adv.approved_at) as month,
        row_number() over (partition by te.organization_id order by month desc) as month_no,
        count(*) as total_approved_advances,
        sum(adv.advance_amount) as total_advance_amount_usd,
        sum(case when adv.status = 'lost' then adv.advance_amount else 0 end) as total_advance_lost_amount_usd
    from 
        {{ active_snapshot('advances_snapshot') }} adv
        left join {{ active_snapshot('contract_snapshot') }} c
            on adv.contract_id = c.contract_id
        left join {{ active_snapshot('teams_snapshot') }} te 
            on c.team_id = te.team_id
        left join last_invoice_paid lip 
            on te.organization_id = lip.organization_id
    where adv.approved_at < least(date_trunc('month', current_date() - interval '2 month'), 
                                 coalesce(last_day(lip.last_invoice_paid_at) + interval '1 day', current_date()))
    group by 1,2
),

advances_created_series as (
    select
        te.organization_id,
        date_trunc('month', adv.created_at) as month,
        row_number() over (partition by te.organization_id order by month desc) as month_no,
        count(*) as total_requested_advances,
        sum(adv.advance_amount) as total_requested_advance_amount_usd
    from 
        {{ active_snapshot('advances_snapshot') }} adv
        left join {{ active_snapshot('contract_snapshot') }} c
            on adv.contract_id = c.contract_id
        left join {{ active_snapshot('teams_snapshot') }} te 
            on c.team_id = te.team_id
        left join last_invoice_paid lip 
            on te.organization_id = lip.organization_id
    where adv.created_at < least(date_trunc('month', current_date() - interval '2 month'), 
                                 coalesce(last_day(lip.last_invoice_paid_at) + interval '1 day', current_date()))
    group by 1,2
),

cards_series as (
    select
        te.organization_id,
        date_trunc('month', ct.created_at) as month,
        row_number() over (partition by te.organization_id order by month desc) as month_no,
        count(*) as total_card_events,
        count(distinct ct.card_id) as total_cards,
        count(distinct ct.contractor_id) as total_card_users, 
        sum(case when ct.type = 'pos_tx' and ct.status = 'approved' then 1 else 0 end) as total_card_transactions,
        sum(case when ct.type = 'pos_tx' and ct.status = 'approved' then ct.account_amount else 0 end) as total_card_transaction_amount_usd
    from {{ active_snapshot('card_transactions_snapshot') }} ct
        left join {{ active_snapshot('contract_snapshot') }} c
            on c.contractor_profile_id = ct.contractor_id
            and c.client_signed_at is not null
            and c.contractor_signed_at is not null
        left join {{ active_snapshot('teams_snapshot') }} te 
            on c.team_id = te.team_id
        left join last_invoice_paid lip 
            on te.organization_id = lip.organization_id
    where ct.created_at < least(date_trunc('month', current_date() - interval '2 month'), 
                                coalesce(last_day(lip.last_invoice_paid_at) + interval '1 day', current_date()))
    group by 1,2
)

select
    org.organization_id,
    org.month_no,
    coalesce(cs.total_contracts_created, 0) as total_contracts_created,
    coalesce(cs.total_eor_created, 0) as total_eor_created,
    coalesce(ccs.total_contracts_completed, 0) as total_contracts_completed,
    coalesce(ccs.total_eor_completed, 0) as total_eor_completed,
    coalesce(ts.total_payin_transactions, 0) as total_payin_transactions,
    coalesce(ts.total_payout_transactions, 0) as total_payout_transactions,
    coalesce(total_invoices_paid, 0) as total_invoices_paid,
    coalesce(total_invoice_amount_usd, 0) as total_invoice_amount_usd,
    coalesce(invs.total_real_contract_invoices_paid, 0) as total_real_contract_invoices_paid,
    coalesce(invs.total_deel_invoices_paid, 0) as total_deel_invoices_paid,
    coalesce(invs.total_real_contract_invoice_amount_usd, 0) as total_real_contract_invoice_amount_usd,
    coalesce(invs.total_deel_invoice_amount_usd, 0) as total_deel_invoice_amount_usd,
    coalesce(revs.total_rev_usd, 0) as total_rev_usd,
    coalesce(cts.total_chat_tickets, 0) as total_chat_tickets,
    coalesce(crs.total_custom_reports, 0) as total_custom_reports,
    coalesce(cfs.total_custom_fields, 0) as total_custom_fields,
    coalesce(sos.total_options_granted, 0) as total_options_granted,
    coalesce(sosc.total_options_created, 0) as total_options_created,
    coalesce(tcs.total_teams_created, 0) as total_teams_created,
    coalesce(pcs.total_profiles_created, 0) as total_profiles_created,
    coalesce(advs.total_approved_advances, 0) as total_approved_advances,
    coalesce(advs.total_advance_amount_usd, 0) as total_advance_amount_usd,
    coalesce(advs.total_advance_lost_amount_usd, 0) as total_advance_lost_amount_usd,
    coalesce(advcs.total_requested_advances, 0) as total_requested_advances,
    coalesce(advcs.total_requested_advance_amount_usd, 0) as total_requested_advance_amount_usd,
    coalesce(cards.total_card_events, 0) as total_card_events,
    coalesce(total_cards, 0) as total_cards,
    coalesce(total_card_users, 0) as total_card_users,
    coalesce(total_card_transactions, 0) as total_card_transactions,
    coalesce(total_card_transaction_amount_usd, 0) as total_card_transaction_amount_usd
    
from
    org_series org
    left join last_invoice_paid lip
        on lip.organization_id = org.organization_id
    left join window_last_invoice_paid wlip
        on wlip.organization_id = org.organization_id
    left join contract_series cs
        on cs.organization_id = org.organization_id
        and cs.month_no = org.month_no
    left join contract_completed_series ccs
        on ccs.organization_id = org.organization_id
        and ccs.month_no = org.month_no
    left join transaction_series ts
        on ts.organization_id = org.organization_id
        and ts.month_no = org.month_no
    left join invoice_series invs
        on invs.organization_id = org.organization_id
        and invs.month_no = org.month_no
    left join revenue_series revs
        on revs.organization_id = org.organization_id
        and revs.month_no = org.month_no
    left join chat_ticket_series cts
        on cts.organization_id = org.organization_id
        and cts.month_no = org.month_no
    left join custom_report_series crs
        on crs.organization_id = org.organization_id
        and crs.month_no = org.month_no
    left join custom_field_series cfs
        on cfs.organization_id = org.organization_id
        and cfs.month_no = org.month_no
    left join stock_options_series sos
        on sos.organization_id = org.organization_id
        and sos.month_no = org.month_no
    left join stock_options_series_created sosc
        on sosc.organization_id = org.organization_id
        and sosc.month_no = org.month_no
    left join teams_created_series tcs
        on tcs.organization_id = org.organization_id
        and tcs.month_no = org.month_no
    left join profiles_created_series pcs
        on pcs.organization_id = org.organization_id
        and pcs.month_no = org.month_no
    left join advances_series advs
        on advs.organization_id = org.organization_id
        and advs.month_no = org.month_no
    left join advances_created_series advcs
        on advcs.organization_id = org.organization_id
        and advcs.month_no = org.month_no
    left join cards_series cards
        on cards.organization_id = org.organization_id
        and cards.month_no = org.month_no

where 
    lip.last_invoice_paid_at is not null  -- has paid at least 1 invoice
    and wlip.window_last_invoice_paid_at is not null  -- has paid at least 1 invoice in the churn prediction data timeframe 
