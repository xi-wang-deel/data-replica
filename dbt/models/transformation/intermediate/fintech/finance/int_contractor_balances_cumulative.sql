-- int_contractor_balances_cumulative

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    unique_key = 'transaction_id',
    tags = ['hourly']
  )
}}

with int_transactions as (
    select *
    from {{ ref('int_transactions') }}
),

base_wallet as ( /*migrated profiles to subledger*/
    select
        profile_id,
        updated_at as profile_subledger_migrated_at
    from {{ ref('stg_deel_public__wallets') }}
    where
        status = 'ACTIVE'
),

fact_withdrawals as (
    select *
    from {{ ref('fact_withdrawals') }}
),

int_profile as (
    select *
    from {{ ref('int_profile') }}
),

dim_organization as (
    select *
    from {{ ref('base_organization') }}
),

int_contract_activity_daily as (
    select *
    from {{ ref('int_contract_activity_daily') }}
),

int_finance_contracts as (
    select *
    from {{ ref('int_finance_contracts') }}
),

contractor_withdrawals_fintech_margin as ( -- to resolve circular reference with contractor_withdrawals_fintech_margin
    select
        transaction_id,
        paid_at as withdrawal_paid_at
    from fact_withdrawals
    where
        status = 'paid'
        and purpose in ('contractor_payment', 'nium_account_closure')
        and withdrawal_id not in (24503, 116, 136, 2212, 6996, 6078, 6995) -- issue from 2019 & 2020. 7 withdrawal with $0 amounts. Not possible to withdraw 0 dollars
),

contractor_profiles__profiles_with_balance_positive as ( /* profiles with at least one transaction with amount <> 0 */
    select distinct profile_id
    from int_transactions
    where abs(amount) > 0
),

contractor_profiles__base as ( /* list all profiles with an IC contract */
    select
        contracts.worker_profile_id as contractor_profile_id,
        contracts.worker_email,

        contractors_client.client_profile_id

    from int_contract_activity_daily as contracts
        left join int_finance_contracts as contractors_client
            on contracts.worker_profile_id = contractors_client.client_profile_id
    where
        contracts.contract_type_main = 'ic'
        and contracts.is_active_on_date = true
        and contracts.contract_id > 0
        and not (contracts.worker_email = 'employ@deel.com')
),

contractor_profiles__standard_contracts as ( /* list profiles with an IC contract and are not clients */
    select
        contractor_profile_id,
        max(client_profile_id) is not null as is_contractor_client,
        true as is_ic_profile_with_ic_contract

    from contractor_profiles__base
    group by all
    having
        is_contractor_client = false
),

contractor_profiles__to_exclude__client_contractors as ( /* IC contract & client */
    select
        contractor_profile_id,
        max(client_profile_id) is not null as is_contractor_client

    from contractor_profiles__base
    group by all
    having
        is_contractor_client = true
),

contractor_profiles_joined as (
    select distinct
        ip.profile_id as contractor_profile_id,
        case
            when ip.profile_id in (35933, 35470, 48207, 43588, 47046) then 'partner'
            when ip.profile_id in (435992, 1045097, 874743, 875299, 853583, 873969, 853464, 56741) then 'contractor' -- these profiles are contractors, but never had an is_active_on_date = true
            when sc.is_ic_profile_with_ic_contract then 'contractor'
            else 'others'
        end as contract_contractor_type
    from int_profile as ip
        left join contractor_profiles__standard_contracts as sc
            on ip.profile_id = sc.contractor_profile_id
    where
        ip.profile_type = 'contractor'
        and ip.profile_category = 'worker'
        and ip.email not in ('employ@deel.com', 'employ+1@deel.com') /* this behaves like a client */
        and exists ( /* keep only profiles with transactions in fact_transactions */
            select 1
            from contractor_profiles__profiles_with_balance_positive as bp
            where bp.profile_id = ip.profile_id
        )
        and not exists ( /* exclude profiles that are both client and contractors */
            select 1
            from contractor_profiles__to_exclude__client_contractors as cp
            where cp.contractor_profile_id = ip.profile_id
        )
),

contractor_profiles as ( /* filter out contract_contractor_type = 'others'*/
    select
        contractor_profile_id,
        contract_contractor_type
    from contractor_profiles_joined
    where
        contract_contractor_type != 'others'
),

active_contracts as (
    select
        worker_profile_id as contractor_profile_id,
        listagg(distinct contract_oid, ', ') within group (order by contract_oid) as currently_active_contract_oids
    from int_finance_contracts
    where
        is_active_now
    group by all
),

coalesce_repayments as (
    select
        advance_id,
        repayment_id
    from int_transactions
    where
        advance_id is not null
        and repayment_id is not null
    group by all
    qualify
    /* only 1 case where a repayment_id has 2 advance_id, this needs to be fixed */
        count(*) over (partition by repayment_id) = 1
),

transaction_history as ( /*base fact_transaction table excluding amount = 0 and negative profiles*/
    select
        t.transaction_id,
        t.profile_id,
        coalesce(t.advance_id, cr.advance_id) as advance_id,
        t.transaction_type,
        t.currency as transaction_currency,
        cpl.contract_contractor_type,

        iff(t.transaction_type = 'pay_out', -1 * abs(t.amount), abs(t.amount)) as amount_local_currency,
        iff(t.transaction_type = 'pay_out', -1 * t.amount_usd, t.amount_usd) as amount_usd,

        case
            when t.contract_id = -205 and t.transaction_type = 'pay_in' then true /*the contract_id -205 is used as an event for migration of the balance to alviere*/
            when t.created_at > bw.profile_subledger_migrated_at then true
            else false
        end as is_subledger_transaction,

        t.created_at,
        case
        /* in pay-out withdrawals transactions the moment the money leaves the account is not the fact_transaction created_at date.
        the date that we should consider to subtract from the balance is the withdrawal_paid_at date */
            when c.transaction_id is not null then coalesce(c.withdrawal_paid_at, t.created_at)
            else t.created_at
        end as paid_at,
        bw.profile_subledger_migrated_at


    from int_transactions as t
        left join contractor_withdrawals_fintech_margin as c
            on t.transaction_id = c.transaction_id
        left join fact_withdrawals as w
            on t.transaction_id = w.transaction_id
        left join base_wallet as bw
            on t.profile_id = bw.profile_id
        left join coalesce_repayments as cr
            on t.repayment_id = cr.repayment_id
        inner join contractor_profiles as cpl
            on t.profile_id = cpl.contractor_profile_id
    where
        t.profile_id > 0
        and abs(t.amount) != 0
        and (not (t.contract_id = -201 and w.status in ('cancelled')) or w.status is null) --excluding cancelled transactions for contract_id -201
),

transaction_history_with_cumulative_sums as (
    select
        profile_id,
        transaction_id,
        advance_id,
        transaction_type,
        transaction_currency,
        contract_contractor_type,

        amount_local_currency,
        amount_usd,

        sum(
            amount_local_currency) over
        (partition by profile_id, transaction_currency order by paid_at) as cumulative_sum_amount_local_currency,
        cumulative_sum_amount_local_currency * amount_usd / amount_local_currency as cumulative_sum_amount_usd,

        /*is_subledger_transaction are transactions where it's not deel's money*/
        sum(iff(is_subledger_transaction, 0, amount_local_currency))
            over (partition by profile_id, transaction_currency order by paid_at)
            as deel_cumulative_sum_amount_local_currency,
        deel_cumulative_sum_amount_local_currency * amount_usd / amount_local_currency as deel_cumulative_sum_amount_usd,
        is_subledger_transaction,

        created_at,
        paid_at

    from transaction_history

),

cumulative_balances as (
    select
        profile_id,
        transaction_id,
        advance_id,

        transaction_type,
        transaction_currency,
        contract_contractor_type,

        amount_local_currency,
        amount_usd,

        cumulative_sum_amount_local_currency,
        cumulative_sum_amount_usd,
        deel_cumulative_sum_amount_local_currency,
        deel_cumulative_sum_amount_usd,
        case
            when cumulative_sum_amount_local_currency < 0
                then rank() over (partition by profile_id, transaction_currency, cumulative_sum_amount_local_currency < 0 order by paid_at)
        end as negative_local_currency_balance_occurrence_counter,

        is_subledger_transaction,

        created_at,
        paid_at
    from transaction_history_with_cumulative_sums
),

/* The below CTEs are needed to create a counter for consecutive negative balances in terms of days
 We need to answer the question: How many consecutive days passed with a negative balance for a contractor for a specific currency?
 Current business need is to track 14 days or more, but this solution will ensure that any number of days can be used */
contractor_balances_ranking as (
    select
        profile_id,
        transaction_id,
        advance_id,
        transaction_type,
        transaction_currency,
        contract_contractor_type,

        amount_local_currency,
        amount_usd,

        cumulative_sum_amount_local_currency,
        cumulative_sum_amount_usd,
        deel_cumulative_sum_amount_local_currency,
        deel_cumulative_sum_amount_usd,

        negative_local_currency_balance_occurrence_counter,
        is_subledger_transaction,

        created_at,
        paid_at,

        /*ranking per profile and transaction for negative balances count*/
        row_number() over (partition by profile_id, transaction_currency order by transaction_id) as rn1,
        row_number()
            over (partition by profile_id, transaction_currency, negative_local_currency_balance_occurrence_counter is null order by transaction_id)
            as rn2
    from cumulative_balances
),

/* Introduce groups for each consecutive block of days with negative currencies */
contractor_balances_with_grouped_transactions as (
    select
        profile_id,
        transaction_id,
        advance_id,
        transaction_type,
        transaction_currency,
        contract_contractor_type,

        amount_local_currency,
        amount_usd,

        cumulative_sum_amount_local_currency,
        cumulative_sum_amount_usd,
        deel_cumulative_sum_amount_local_currency,
        deel_cumulative_sum_amount_usd,

        negative_local_currency_balance_occurrence_counter,
        is_subledger_transaction,

        created_at,
        paid_at,

        /* This introduces a "group ID" for each chunk of consecutive records with same currency balance sign (+ or -) */
        rn1 - rn2 as group_id,

        /* Row number within each groups */
        case
            when negative_local_currency_balance_occurrence_counter is not null
                then row_number() over (partition by profile_id, transaction_currency, group_id order by transaction_id)
        end as group_row_number,

        /* Timestamp from the next transaction, or current timestamp if it's the last transaction
        For negative balances */
        coalesce(
            case
                when negative_local_currency_balance_occurrence_counter is not null
                    then lead(created_at) over (partition by profile_id, transaction_currency order by transaction_id)
            end,
            current_timestamp()
        ) as lead_for_negative_created_at,

        /* Calculate the difference (measured in days) between the consecutive transactions */
        datediff('day', created_at, lead_for_negative_created_at) as difference_for_negative_in_days
    from contractor_balances_ranking
),

contractor_balances_with_consecutive_negative_balance_counter as (
    select
        profile_id,
        transaction_id,
        advance_id,
        transaction_type,
        transaction_currency,
        contract_contractor_type,

        amount_local_currency,
        amount_usd,

        cumulative_sum_amount_local_currency,
        cumulative_sum_amount_usd,
        deel_cumulative_sum_amount_local_currency,
        deel_cumulative_sum_amount_usd,

        negative_local_currency_balance_occurrence_counter,
        is_subledger_transaction,

        created_at,
        paid_at,


        /* Sum all over the differences within each group to get since how many days the balance is negative
        but only sum if the local currency balance is negative */
        case
            when negative_local_currency_balance_occurrence_counter is not null
                then sum(difference_for_negative_in_days) over (partition by profile_id, transaction_currency, group_id order by paid_at)
        end as consecutively_negative_balance_in_days
    from contractor_balances_with_grouped_transactions
),

final as (
    select
        -- IDs
        cb.transaction_id,
        cb.profile_id,
        cb.advance_id,

        -- Strings
        cb.transaction_type,
        cb.transaction_currency,
        cb.contract_contractor_type,
        dp.email,

        -- Numerics
        cb.amount_local_currency,
        cb.amount_usd,
        cb.cumulative_sum_amount_local_currency,
        cb.cumulative_sum_amount_usd,
        cb.deel_cumulative_sum_amount_local_currency,
        cb.deel_cumulative_sum_amount_usd,

        -- Booleans
        cb.negative_local_currency_balance_occurrence_counter,
        cb.is_subledger_transaction,
        dp.is_contractor_blocked,
        do.is_trading_company,
        do.name = 'Deel HQ' as is_deel_internal,
        iff(ac.contractor_profile_id is not null, true, false) as has_currently_active_contract,
        ac.currently_active_contract_oids,
        cb.consecutively_negative_balance_in_days,
        datediff('day', dp.profile_blocked_at, current_timestamp()) as blocked_for_days,
        -- Dates

        -- Timestamps
        cb.created_at,
        cb.paid_at,
        dp.profile_blocked_at

        -- Semi-structured data

    from contractor_balances_with_consecutive_negative_balance_counter as cb
        left join active_contracts as ac
            on cb.profile_id = ac.contractor_profile_id
        left join int_profile as dp
            on cb.profile_id = dp.profile_id
        left join dim_organization as do
            on dp.last_organization_id = do.organization_id
)

select *
from final
