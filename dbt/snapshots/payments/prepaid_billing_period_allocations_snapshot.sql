-- prepaid_billing_period_allocations_snapshot

{% snapshot prepaid_billing_period_allocations_snapshot %}

{{
    config(
        tags = ['daily', 'payment_snapshot', 'snapshot'],
        target_schema = 'payments',
        unique_key = 'prepaid_billing_period_allocation_id',
        strategy = 'check',
        check_cols = 'all'
    )
}}

    select
        -- Primary Key
        prepaid_billing_period_allocation_id,

        -- IDs
        prepaid_billing_period_id,
        organization_id,
        legal_entity_id,

        -- Strings
        product_type,

        -- Numerics
        amount,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ ref('prepaid_billing_period_allocations') }}

{% endsnapshot %}