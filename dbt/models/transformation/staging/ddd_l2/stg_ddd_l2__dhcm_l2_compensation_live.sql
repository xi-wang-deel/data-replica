-- stg_ddd_l2__dhcm_l2_compensation_live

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
        id as compensation_id,


        -- IDs
        _transaction_id as transaction_id,
        worker_id,
        _id,

        -- Strings
        cycle,
        scale,
        rate,
        _source_table as source_table,
        _version as version,
        currency,
        _source_schema as source_schema,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        _processing_timestamp as processing_timestamp,
        _source_ts_ms as source_system_timestamp,

        -- Semi-structured data
        variable_compensations

        -- Other

    from {{ source('ddd_l2', 'dhcm_l2_compensation_live') }}
)

select *
from final
