-- stg_ddd_l2__hris_l2_dynamic_group_live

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
        id as dynamic_group_id,

        -- IDs
        member_ids,
        _transaction_id as transaction_id,
        organization_id,
        _id,

        -- Strings
        _source_table as source_table,
        _source_schema as source_schema,
        _version as version,
        name,
        dql_expression,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        _source_ts_ms as source_system_timestamp,
        updated_at,
        _processing_timestamp as processing_timestamp

        -- Semi-structured data

        -- Other

    from {{ source('ddd_l2', 'hris_l2_dynamic_group_live') }}
)

select *
from final
