-- int_vendor_payments

{{ config(
    materialized = 'table',
    unique_key = 'vendor_payment_id',
    schema = 'fintech',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['p.vendor_payment_id', 'b.vendor_bill_id','c.vendor_credit_id','p.created_at']) }} as unique_key,
        p.vendor_payment_id,
        b.vendor_bill_id,
        c.vendor_credit_id,
        p.netsuite_id,
        p.vendor_id,
        p.creator_id,
        p.authorizer_id,
        p.financial_transaction_id,
        p.debtor_financial_account_id,
        p.beneficiary_vendor_bank_account_id,
        p.ap_mapping_id,
        p.deel_legal_entity_id,
        -- Strings
        p.memo,
        p.currency,
        b.amount_total as bill_amount_total,
        c.amount_total as credit_amount_total,
        c.amount_unapplied as credit_amount_unapplied_total,
        p.status,
        case when b.vendor_bill_id is not null then 'bill' when c.vendor_credit_id is not null then 'credit'
        end as payment_type,
        p.creator_type,
        p.result,
        p.operation_result,
        p.deny_reason,
        p.client_ref,
        -- Numerics
        p.exchange_rate,
        p.amount_total_from_bills,
        p.amount_total_from_credits,
        -- Booleans
        -- Dates
        p.authorized_at,
        -- Timestamps
        p.created_at,
        p.updated_at,
        p._fivetran_synced
        -- Semi-structured data
    from {{ ref('stg_deel_treasury__vendor_payments') }} as p
        left join {{ ref('stg_deel_treasury__vendor_bills') }} as b
            on p.vendor_payment_id = b.vendor_payment_id
        left join {{ ref('stg_deel_treasury__vendor_credits') }} as c
            on p.vendor_payment_id = c.vendor_payment_id
)

select *
from final
