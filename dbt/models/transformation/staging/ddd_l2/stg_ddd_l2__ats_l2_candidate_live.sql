-- stg_ddd_l2__ats_l2_candidate_live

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
        id as candidate_id,

        -- IDs
        _id,
        application_ids,
        organization_id,
        _transaction_id as transaction_id,

        -- Strings
        phone_number,
        first_name,
        _source_schema as source_schema,
        _version as version,
        _source_table as source_table,
        email,
        last_name,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        _processing_timestamp as processing_timestamp,
        _source_ts_ms as source_system_timestamp

        -- Semi-structured data

        -- Other

    from {{ source('ddd_l2', 'ats_l2_candidate_live') }}
)

select *
from final
