-- stg_ddd_l2__cexp_l2_payment_method_live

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
        id as payment_method_id,

        -- IDs
        _id,
        _transaction_id as transaction_id,
        organization_id,

        -- Strings
        method_name,
        _version as version,
        type,
        _source_table as source_table,
        _source_schema as source_schema,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        refreshed_at,
        _processing_timestamp as processing_timestamp,
        updated_at,
        _source_ts_ms as source_system_timestamp,

        -- Semi-structured data

        -- Other
        payload

    from {{ source('ddd_l2', 'cexp_l2_payment_method_live') }}
)

select *
from final
