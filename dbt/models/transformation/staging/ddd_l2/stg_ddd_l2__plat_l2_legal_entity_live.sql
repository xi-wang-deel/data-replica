-- stg_ddd_l2__plat_l2_legal_entity_live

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
        id as legal_entity_id,

        -- IDs
        _transaction_id as transaction_id,
        _id,
        organization_id,

        -- Strings
        _version as version,
        name,
        _source_table as source_table,
        _source_schema as source_schema,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        archived_at,
        _processing_timestamp as processing_timestamp,
        _source_ts_ms as source_system_timestamp,
        created_at,

        -- Semi-structured data

        -- Other
        registration_address,
        mailing_address

    from {{ source('ddd_l2', 'plat_l2_legal_entity_live') }}
)

select *
from final
