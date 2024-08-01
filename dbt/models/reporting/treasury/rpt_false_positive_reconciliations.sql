-- rpt_false_positive_reconciliations.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['bi_daily']
) }}

with base_transactions as (
    select
        t.financial_transaction_id,
        t.financial_account_id,
        t.provider,
        t.created_at,
        t.usd_amount,
        r.is_reconciled = true
        and r.deel_platform_type in ('Invoice', 'InvoicePaymentTransaction', 'Withdrawal', 'Payslip')
        and r.deel_platform_id is null
            as platform_id_is_null,
        r.is_reconciled = true
        and r.deel_platform_type in ('Invoice', 'InvoicePaymentTransaction')
        and t.direction = 'OUTGOING'
        and r.receiver_id is null
            as outgoing_receiver_id_null,
        r.is_reconciled = true
        and r.deel_platform_type in ('Withdrawal', 'Payslip')
        and t.direction = 'INCOMING'
        and r.receiver_id is null
            as incoming_receiver_id_is_null,
        r.is_reconciled = true
        and r.deel_platform_type is null
        and t.direction = 'INCOMING'
        and r.type in ('Third Party', 'Returned')
            as incoming_platform_type_is_null,
        r.is_reconciled = true
        and r.deel_platform_type is null
        and t.direction = 'OUTGOING'
        and r.type in ('Third Party', 'Returned')
            as outgoing_platform_type_is_null,
        r.is_reconciled = true
        and r.deel_platform_type is null
        and r.type = 'Undefined'
            as undefined_platform_id_is_null,
        r.deel_platform_type = 'Withdrawal'
        and w.withdrawal_id is not null
        and w.purpose != 'contractor_payment'
            as client_refund_as_withdrawal

    from {{ ref('stg_deel_treasury__reconciliations') }} as r
        left join {{ ref('stg_deel_treasury__financial_transactions') }} as t
            on r.reconciliation_id = t.reconciliation_id
        left join {{ ref('fact_withdrawals') }} as w
            on r.deel_platform_id = w.withdrawal_id
    where
        t.financial_transaction_id is not null
),

base_intercompany as (
    select
        intercompany_transaction_id,
        buyer_tms_transaction_id,
        buyer_created_at,
        buyer_amount_usd,
        buyer_account,
        buyer_provider,
        receiver_tms_transaction_id is null as intercompany_null_receiver,
        abs(datediff(day, buyer_created_at, receiver_created_at)) > 5 as intercompany_diff_dates,
        buyer_amount_usd < 10000 and buyer_provider not in ('binance', 'coinbase') as intercompany_less_than_10k,
        count(*) as count_intercompany_transactions

    from {{ ref('fintech_intercompany_transactions') }}
    group by all
),

final as (
    select
        cast(financial_transaction_id as string) as id,
        financial_transaction_id as financial_transaction_id,
        'financial_transaction_id' as id_type,
        financial_account_id,
        provider,
        created_at,
        usd_amount,
        false_positive_type
    from
        base_transactions
        unpivot
        (value for false_positive_type in (
            platform_id_is_null,
            outgoing_receiver_id_null,
            incoming_receiver_id_is_null,
            incoming_platform_type_is_null,
            outgoing_platform_type_is_null,
            undefined_platform_id_is_null,
            client_refund_as_withdrawal
        ))
    where value = true

    union all

    select
        intercompany_transaction_id as id,
        buyer_tms_transaction_id as financial_transaction_id,
        'buyer_tms_transaction_id' as id_type,
        buyer_account as financial_account_id,
        buyer_provider as provider,
        buyer_created_at as created_at,
        buyer_amount_usd as usd_amount,
        false_positive_type
    from
        base_intercompany
        unpivot
        (value for false_positive_type in (
            intercompany_null_receiver,
            intercompany_diff_dates,
            intercompany_less_than_10k
        ))
    where value = true

    union all

    select
        cast(t.financial_transaction_id as string) as id,
        t.financial_transaction_id as financial_transaction_id,
        'financial_transaction_id' as id_type,
        t.financial_account_id,
        t.provider,
        t.created_at,
        t.usd_amount,
        iff(r.deel_platform_type = 'Payslip', 'PAYSLIP_DUPLICATED', 'WITHDRAWAL_DUPLICATED') as false_positive_type
    from {{ ref('stg_deel_treasury__reconciliations') }} as r
        left join {{ ref('stg_deel_treasury__financial_transactions') }} as t
            on r.reconciliation_id = t.reconciliation_id
    where
        r.deel_platform_type in ('Payslip', 'Withdrawal')
        and t.direction = 'OUTGOING'
        and t.provider not in ('bvnk') --bnvk always has 2 financial transactions (1 amount + 1 fee), so this check is not applicable.
        and r.is_reconciled = true
    qualify sum(1) over (partition by r.deel_platform_id, r.deel_platform_type) > 1
)

select
    -- IDs
    {{ dbt_utils.generate_surrogate_key(['id', 'created_at', 'false_positive_type']) }} as false_positive_reconciliation_id,
    id,
    financial_transaction_id,
    financial_account_id,
    -- Strings
    id_type,
    false_positive_type,
    provider,
    -- Numerics
    usd_amount,
    -- Booleans
    -- Dates
    -- Timestamps
    created_at
    -- Semi-structured data
from final
