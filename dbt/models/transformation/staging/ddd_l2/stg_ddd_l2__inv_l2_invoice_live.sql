-- stg_ddd_l2__inv_l2_invoice_live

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
        id as invoice_id,

        -- IDs
        _id,
        bill_from_entity_id,
        _transaction_id as transaction_id,
        line_item_ids,
        paid_at,
        organization_id,
        worker_id,

        contract_id,
        bill_to_entity_id,

        -- Strings
        status,
        _source_table as source_table,
        label,
        _source_schema as source_schema,
        amount,
        currency,
        _version as version,
        description,
        type,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        issued_at,
        due_date,
        _source_ts_ms as source_system_timestamp,
        _processing_timestamp as processing_timestamp

        -- Semi-structured data

        -- Other

    from {{ source('ddd_l2', 'inv_l2_invoice_live') }}
)

select *
from final
