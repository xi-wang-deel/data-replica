-- stg_ddd_l2__extra_l2_coworking_live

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
        id as coworking_id,

        -- IDs
        worker_id,
        _transaction_id as transaction_id,
        provider,
        provider_priority,
        _id,
        organization_id,
        contract_id,

        -- Strings
        _source_table as source_table,
        _version as version,
        monthly_price,
        status,
        type,
        currency,
        _source_schema as source_schema,

        -- Numerics

        -- Booleans

        -- Dates
        membership_end_date,

        -- Timestamps
        _processing_timestamp as processing_timestamp,
        _source_ts_ms as source_system_timestamp,
        membership_start_date,
        request_date

        -- Semi-structured data

        -- Other

    from {{ source('ddd_l2', 'extra_l2_coworking_live') }}
)

select *
from final
