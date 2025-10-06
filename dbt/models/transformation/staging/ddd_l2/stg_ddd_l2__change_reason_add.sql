-- stg_ddd_l2__change_reason_add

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
        transaction_id,

        -- IDs
        organization_id,
        _id,
        id,

        -- Strings
        reason,
        reason_description,
        additional_info,

        _version as version,
        _source_schema as source_schema,

        -- Timestamps
        _source_ts_ms as source_system_timestamp,
        _processing_timestamp as processing_timestamp,
        _record_merged_at as record_merged_at


    from {{ source('ddd_change_reason', 'change_reason_add') }}
)

select *
from final
