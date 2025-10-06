-- stg_ddd_l2__cexp_l2_payment_statement_live

{{
  config(
    materialized = 'view',
    schema = 'ddd_l2',
    tags = ['ddd_source']
  )
}}

with final as (
    select
        -- Primary Key
        id as payment_statement_id,

        -- IDs
        _id,
        payment_method_id,
        bill_to_entity_id,
        bill_from_entity_id,
        organization_id,
        _transaction_id as transaction_id,

        -- Strings
        _version as version,
        _source_schema as source_schema,
        reconciliation_status,
        label,
        currency,
        status,
        _source_table as source_table,
        amount,
        payment_initiated_by,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        _source_ts_ms as source_system_timestamp,
        money_received_at,
        _processing_timestamp as processing_timestamp,

        -- Semi-structured data

        -- Other
        user_rates,
        child_invoice_ids

    from {{ source('ddd_l2', 'cexp_l2_payment_statement_live') }}
)

select *
from final
