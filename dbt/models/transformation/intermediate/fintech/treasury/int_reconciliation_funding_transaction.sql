-- int_reconciliation_funding_transaction

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    unique_key = 'transaction_id',
    tags = ['hourly']
  )
}}

with int_transactions as (
    select
        transaction_id,
        profile_id,
        contract_id,
        iff(contract_id = -218, try_cast(item_id as int), invoice_id) as invoice_id, /* for this contract, the invoice_id is null in int_transactions */
        advance_id,
        item_id,
        repayment_id,
        transaction_type,
        currency,
        amount,
        amount_usd,
        created_at,
        _fivetran_synced

    from {{ ref('int_transactions') }}
),

treasury_reconciliations_agg as ( -- reconciled treasury financial transactions
    select
        r.deel_platform_id,
        r.deel_platform_type,
        r.reconciliation_id,
        r.is_processed,
        t.created_at as transaction_created_at,
        sum(iff(t.direction = 'INCOMING', t.usd_amount, t.usd_amount * -1)) as usd_amount,
        sum(iff(t.direction = 'INCOMING', t.fee * div0(t.usd_amount, t.amount), t.fee * div0(t.usd_amount, t.amount) * -1)) as usd_fee,
        sum(iff(t.direction = 'INCOMING', t.amount, t.amount * -1)) as amount,
        sum(iff(t.direction = 'INCOMING', t.fee, t.fee * -1)) as fee
    from {{ ref('int_treasury_transactions') }} as t
        left join {{ ref('int_treasury_reconciliations') }} as r
            on t.reconciliation_id = r.reconciliation_id
    where
        r.is_reconciled = true
        and r.deel_platform_type = 'Transaction'
    group by all
),

treasury_reconciliations as (-- fix deel_platform_id in TMS to join with transaction_id
    /*
    the deel_platform_id in TMS sometimes is not using the right transaction_id, instead it's joining a pay-in with a pay-out with a similar amount
    the id_adjustment will fix the deel_platform_type by subtracting 0, 1 or 2 to find the correct pay-in transaction
     */
    select
        t.deel_platform_id,
        t.deel_platform_type,
        case
            when ft0.transaction_id is not null then 0
            when ft1.transaction_id is not null then 1
            when ft2.transaction_id is not null then 2
        end as id_adjustment,
        t.deel_platform_id - coalesce(id_adjustment, 0) as transaction_id,
        t.reconciliation_id,
        t.usd_amount,
        t.usd_fee,
        t.amount,
        t.fee,
        t.is_processed,
        t.transaction_created_at,
        row_number() over (partition by t.deel_platform_id - id_adjustment order by id_adjustment asc) as rn

    from treasury_reconciliations_agg as t
        left join int_transactions as ft0
            on
                t.deel_platform_id = ft0.transaction_id
                and ft0.transaction_type = 'pay_in'
        left join int_transactions as ft1
            on
                t.deel_platform_id - 1 = ft1.transaction_id
                and ft1.transaction_type = 'pay_in'
        left join int_transactions as ft2
            on
                t.deel_platform_id - 2 = ft2.transaction_id
                and ft2.transaction_type = 'pay_in'
    qualify
    -- (2024-09) there are 2 transactions that will cause duplication. Applying a row_number to filter out
        rn = 1
),

final as (
    select
        -- IDs
        transaction_id,
        deel_platform_id,
        reconciliation_id,

        -- Strings
        deel_platform_type,

        -- Numerics
        usd_amount,
        usd_fee,
        amount,
        fee,

        -- Booleans
        is_processed,
        -- Dates

        -- Timestamps
        transaction_created_at

        -- Semi-structured data

    from treasury_reconciliations
)

select *
from final
