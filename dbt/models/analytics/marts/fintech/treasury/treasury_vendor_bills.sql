-- treasury_vendor_bills

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    unique_key = 'vendor_bill_id',
    tags = ['hourly']
  )
}}


with final as (
    select
        -- IDs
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
        is_synced_from_netsuite,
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

    from {{ ref('int_vendor_bills') }}
)
select * from final