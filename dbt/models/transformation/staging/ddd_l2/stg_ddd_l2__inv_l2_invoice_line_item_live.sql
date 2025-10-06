-- stg_ddd_l2__inv_l2_invoice_line_item_live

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
        id as invoice_line_item_id,

        -- IDs
        invoice_id,
        worker_id,
        _id,
        _transaction_id as transaction_id,
        organization_id,

        -- Strings
        _version as version,
        amount,
        description,
        quantity,
        currency,
        _source_schema as source_schema,
        _source_table as source_table,
        type,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        _processing_timestamp as processing_timestamp,
        _source_ts_ms as source_system_timestamp

        -- Semi-structured data

        -- Other

    from {{ source('ddd_l2', 'inv_l2_invoice_line_item_live') }}
)

select *
from final
