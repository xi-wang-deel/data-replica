-- month_metrics.sql
{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "business_control",
    tags = ["hourly", "business_control"]
) }}

with active_organizations as (
    select
        date as month,
        count(distinct organization_id) as active_organizations
    from {{ ref('fact_organization_activity') }}
    where total_invoices_paid > 0
    group by 1
),

contractor_invoices_paid_at as (
    select
        date_trunc('day', paid_at) as date,
        contractor_profile_id,
        count(*) as count_total_invoices_paid_at
    from {{ ref('base_invoices') }}
    where
        is_paid = true
        and contractor_profile_id is not null
        and type not in ('REFUND_STATEMENT', 'CREDIT_NOTE')
    group by 1,2
    order by 1,2
),

active_contractors as (
    select
        date_trunc('month', aca.date) as month,
        count(distinct aca.contractor_profile_id) as active_contractors
    from {{ ref('all_contracts_activity') }} aca
        inner join contractor_invoices_paid_at i
            on aca.contractor_profile_id = i.contractor_profile_id and aca.date = i.date
    where i.count_total_invoices_paid_at > 0
    group by 1
),

active_contracts as (
    select
        date_trunc('month', aca.date) as month,
        count(distinct aca.contract_oid) as total_active_contracts,
        count(distinct case when aca.contract_type_main != 'eor' then aca.contract_oid end) as total_active_noneor_contracts,
        count(distinct case when aca.contract_type_main = 'eor' then aca.contract_oid end) as total_active_eor_contracts,
        count(distinct case when aca.contract_type_main = 'eor' and ec.exclusivity_end > current_date() then aca.contract_oid end) as total_exclusive_eor_contracts_active,
        count(distinct case when aca.contract_type_main = 'eor' and (ec.exclusivity_end < current_date() or ec.exclusivity_end is null) then aca.contract_oid end) as total_nonexclusive_eor_contracts_active,
        count(distinct case when aca.contract_type_main = 'eor' and c.effective_date <= aca.date then aca.contract_oid end) as total_eor_contracts_effective,
        count(distinct case when aca.contract_type_main = 'eor' and ec.exclusivity_end > current_date() and c.effective_date <= aca.date then aca.contract_oid end) as total_exclusive_eor_contracts_effective,
        count(distinct case when aca.contract_type_main = 'eor' and (ec.exclusivity_end < current_date() or ec.exclusivity_end is null) and c.effective_date <= aca.date then aca.contract_oid end) as total_nonexclusive_eor_contracts_effective
    from {{ ref('all_contracts_activity') }} aca
    left join {{ ref('stg_deel_public__eor_contracts') }} ec
            on aca.contract_id = ec.contract_id
    left join {{ ref('fact_contracts') }} c
            on c.contract_id = aca.contract_id
    where aca.is_month_last_day_or_now = 1
    group by 1
),

revenue_streams as (
    select
        concat(month, '-01') as month,
        sum(case when revenue_stream = 'advanceFee' then actual_revenue else 0 end) as rev_advance_fee,
        sum(case when revenue_stream = 'deelCardsDeliveryFee' then actual_revenue else 0 end) as rev_deel_cards_delivery_fee,
        sum(case when revenue_stream = 'deelCardsInterchange' then actual_revenue else 0 end) as rev_deel_cards_interchange,
        sum(case when revenue_stream = 'deelCardsNewCardFee' then actual_revenue else 0 end) as rev_deel_cards_new_fee,
        sum(case when revenue_stream = 'deelShield' then actual_revenue else 0 end) as rev_deel_shield,
        sum(case when revenue_stream = 'dlocal' then actual_revenue else 0 end) as rev_dlocal,
        sum(case when revenue_stream = 'dpaAgreement' then actual_revenue else 0 end) as rev_dpa_agreement,
        sum(case when revenue_stream = 'earlyPayout' then actual_revenue else 0 end) as rev_early_payout,
        sum(case when revenue_stream = 'eorRevenues' then actual_revenue else 0 end) as rev_eor_revenues,
        sum(case when revenue_stream = 'eorRevenuesGrid' then actual_revenue else 0 end) as rev_eor_revenues_grid,
        sum(case when revenue_stream = 'equipment' then actual_revenue else 0 end) as rev_equipment,
        sum(case when revenue_stream = 'fxAdvanceFee' then actual_revenue else 0 end) as rev_fx_advance_fee,
        sum(case when revenue_stream = 'fxDeelCards' then actual_revenue else 0 end) as rev_fx_deel_cards,
        sum(case when revenue_stream = 'fxDeelCardSpend' then actual_revenue else 0 end) as rev_fx_deel_cards_spend,
        sum(case when revenue_stream = 'fxDeelCrypto' then actual_revenue else 0 end) as rev_fx_deel_crypto,
        sum(case when revenue_stream = 'fxPayinSpread' then actual_revenue else 0 end) as rev_fx_payin_spread,
        sum(case when revenue_stream = 'fxPayoutSpread' then actual_revenue else 0 end) as rev_fx_payout_spread,
        sum(case when revenue_stream = 'payinProviderFixed' then actual_revenue else 0 end) as rev_payin_provider_fixed,
        sum(case when revenue_stream = 'payinProviderVariable' then actual_revenue else 0 end) as rev_pain_provider_variable,
        sum(case when revenue_stream = 'paymentFees' then actual_revenue else 0 end) as rev_payment_fees,
        sum(case when revenue_stream = 'payoneer' then actual_revenue else 0 end) as rev_payoneer,
        sum(case when revenue_stream = 'payoneerBankTransfer' then actual_revenue else 0 end) as rev_payoneer_bank_transfer,
        sum(case when revenue_stream = 'payoutExchangeFixed' then actual_revenue else 0 end) as rev_payout_exchange_fixed,
        sum(case when revenue_stream = 'payoutExchangeVariable' then actual_revenue else 0 end) as rev_payout_exchange_variable,
        sum(case when revenue_stream = 'payoutProviderFixed' then actual_revenue else 0 end) as rev_payout_provider_fixed,
        sum(case when revenue_stream = 'payoutProviderVariable' then actual_revenue else 0 end) as rev_payout_provider_variable,
        sum(case when revenue_stream = 'paypal' then actual_revenue else 0 end) as rev_paypal,
        sum(case when revenue_stream = 'saasFees' then actual_revenue else 0 end) as rev_saas_fees,
        sum(case when revenue_stream = 'serviceFees' then actual_revenue else 0 end) as rev_service_fees,
        sum(case when revenue_stream = 'transferwiseFee' then actual_revenue else 0 end) as rev_transferwise_fee,
        sum(case when revenue_stream = 'transferwiseRevenue' then actual_revenue else 0 end) as rev_transferwise_revenue,
        sum(case when revenue_stream = 'sorted' then actual_revenue else 0 end) as rev_sorted,
        sum(case when revenue_stream = 'subrental' then actual_revenue else 0 end) as rev_subrental,
        sum(case when revenue_stream = 'deelPremium' then actual_revenue else 0 end) as rev_deel_premium
    from {{ ref('revenue_summary') }}
    group by 1
)

select
    coalesce(org.month, con.month, c.month, rev.month) as month,
    coalesce(org.active_organizations, 0) as active_organizations,
    coalesce(con.active_contractors, 0) as active_contractors,
    -- Contracts
    coalesce(c.total_active_contracts, 0) as total_active_contracts,
    coalesce(c.total_active_noneor_contracts, 0) as total_active_noneor_contracts,
    coalesce(c.total_active_eor_contracts, 0) as total_active_eor_contracts,
    coalesce(c.total_exclusive_eor_contracts_active, 0) as total_exclusive_eor_contracts_active,
    coalesce(c.total_nonexclusive_eor_contracts_active, 0) as total_nonexclusive_eor_contracts_active,
    coalesce(c.total_eor_contracts_effective, 0) as total_eor_contracts_effective,
    coalesce(c.total_exclusive_eor_contracts_effective, 0) as total_exclusive_eor_contracts_effective,
    coalesce(c.total_nonexclusive_eor_contracts_effective, 0) as total_nonexclusive_eor_contracts_effective,
    -- Revenues
    coalesce(rev.rev_advance_fee, 0) as rev_advance_fee,
    coalesce(rev.rev_deel_cards_delivery_fee, 0) as rev_deel_cards_delivery_fee,
    coalesce(rev.rev_deel_cards_interchange, 0) as rev_deel_cards_interchange,
    coalesce(rev.rev_deel_cards_new_fee, 0) as rev_deel_cards_new_fee,
    coalesce(rev.rev_deel_shield, 0) as rev_deel_shield,
    coalesce(rev.rev_dlocal, 0) as rev_dlocal,
    coalesce(rev.rev_dpa_agreement, 0) as rev_dpa_agreement,
    coalesce(rev.rev_early_payout, 0) as rev_early_payout,
    coalesce(rev.rev_eor_revenues, 0) as rev_eor_revenues,
    coalesce(rev.rev_eor_revenues_grid, 0) as rev_eor_revenues_grid,
    coalesce(rev.rev_equipment, 0) as rev_equipment,
    coalesce(rev.rev_fx_advance_fee, 0) as rev_fx_advance_fee,
    coalesce(rev.rev_fx_deel_cards, 0) as rev_fx_deel_cards,
    coalesce(rev.rev_fx_deel_cards_spend, 0) as rev_fx_deel_cards_spend,
    coalesce(rev.rev_fx_deel_crypto, 0) as rev_fx_deel_crypto,
    coalesce(rev.rev_fx_payin_spread, 0) as rev_fx_payin_spread,
    coalesce(rev.rev_fx_payout_spread, 0) as rev_fx_payout_spread,
    coalesce(rev.rev_payin_provider_fixed, 0) as rev_payin_provider_fixed,
    coalesce(rev.rev_pain_provider_variable, 0) as rev_pain_provider_variable,
    coalesce(rev.rev_payment_fees, 0) as rev_payment_fees,
    coalesce(rev.rev_payoneer, 0) as rev_payoneer,
    coalesce(rev.rev_payoneer_bank_transfer, 0) as rev_payoneer_bank_transfer,
    coalesce(rev.rev_payout_exchange_fixed, 0) as rev_payout_exchange_fixed,
    coalesce(rev.rev_payout_exchange_variable, 0) as rev_payout_exchange_variable,
    coalesce(rev.rev_payout_provider_fixed, 0) as rev_payout_provider_fixed,
    coalesce(rev.rev_payout_provider_variable, 0) as rev_payout_provider_variable,
    coalesce(rev.rev_paypal, 0) as rev_paypal,
    coalesce(rev.rev_saas_fees, 0) as rev_saas_fees,
    coalesce(rev.rev_service_fees, 0) as rev_service_fees,
    coalesce(rev.rev_transferwise_fee, 0) as rev_transferwise_fee,
    coalesce(rev.rev_transferwise_revenue, 0) as rev_transferwise_revenue,
    coalesce(rev.rev_sorted, 0) as rev_sorted,
    coalesce(rev.rev_subrental, 0) as rev_subrental,
    coalesce(rev.rev_deel_premium, 0) as rev_deel_premium
from 
    active_organizations org
    left join active_contractors con
        on org.month = con.month
    left join active_contracts c
        on org.month = c.month
    left join revenue_streams rev
        on org.month = rev.month
where coalesce(org.month, con.month, c.month, rev.month) is not null
order by 1 desc
