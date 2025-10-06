-- int_vendor_bills

{{ config(
    materialized = 'view',
    unique_key = 'vendor_bill_id',
    schema = 'fintech',
    tags = ['hourly']
) }}

with final as (
    select
        vendor_bill_id,
        netsuite_id,
        vendor_id,
        vendor_payment_id,
        deel_legal_entity_id,
        creator_id,
        reviewer_id,
        -- Strings
        status,
        currency,
        memo,
        reference,
        -- Numerics
        amount_total,
        exchange_rate,
        -- Booleans
        iff(creator_id is null, true, false) as is_synced_from_netsuite,
        -- Dates
        due_date,
        posting_period,
        -- Timestamps
        issued_at,
        created_at,
        reviewed_at,
        updated_at,
        _fivetran_synced
        -- Semi-structured data

    from {{ ref('stg_deel_treasury__vendor_bills') }}
)

select * from final
