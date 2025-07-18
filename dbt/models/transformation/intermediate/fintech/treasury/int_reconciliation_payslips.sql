-- int_reconciliation_payslips

{{ config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['hourly']
) }}

with base_tms as (
    select
        itr.deel_platform_type,
        itr.deel_platform_id as payslip_id,
        itr.deel_platform_id,
        itt.financial_account_id,
        itt.currency,
        itr.is_reconciled as is_tms_reconciled,

        array_agg(itt.financial_transaction_id) as financial_transaction_id_array,
        array_agg(itt.reconciliation_id) as reconciliation_id_array,
        array_agg(round(itt.amount, 2)::string) as transaction_amount_array,

        count(distinct itt.direction) > 1 as has_outgoing_amount,
        sum(itt.amount) as transaction_amount,
        sum(itt.usd_amount) as transaction_amount_usd,
        sum(itt.fee) as fee,
        min(itt.created_at) as transaction_created_date,
        count(distinct itt.financial_transaction_id) as count_tms_transactions,
        count(distinct itt.reconciliation_id) as count_tms_reconciliations


    from {{ ref('int_treasury_transactions') }} as itt
        left join {{ ref('int_treasury_reconciliations') }} as itr
            on itt.reconciliation_id = itr.reconciliation_id
    where
        itr.deel_platform_type = 'Payslip'
        and itr.is_processed = true
    group by all
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['deel_platform_id', 'financial_transaction_id_array']) }}
            as unique_key,
        payslip_id,
        deel_platform_id,
        financial_account_id,
        -- Strings

        -- Numerics
        transaction_amount,
        transaction_amount_usd,
        fee,
        count_tms_transactions,
        count_tms_reconciliations,

        -- Booleans
        deel_platform_type,
        currency,
        is_tms_reconciled,
        has_outgoing_amount,
        -- Dates

        -- Timestamps
        transaction_created_date,

        -- Semi-structured data
        financial_transaction_id_array,
        reconciliation_id_array,
        transaction_amount_array

    from base_tms
)

select * from final
