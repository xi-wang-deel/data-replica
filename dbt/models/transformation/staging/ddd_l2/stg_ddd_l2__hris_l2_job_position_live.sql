-- stg_ddd_l2__hris_l2_job_position_live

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
        id as job_position_id,

        -- IDs
        organization_id,
        _id,
        _transaction_id as transaction_id,
        job_title_id,
        worker_id,
        seniority_id,

        -- Strings
        status,
        reason,
        _source_schema as source_schema,
        priority,
        _source_table as source_table,
        _version as version,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        _source_ts_ms as source_system_timestamp,
        _processing_timestamp as processing_timestamp,
        current_start_date,
        relation_created_at,

        -- Semi-structured data
        worker_positions

        -- Other

    from {{ source('ddd_l2', 'hris_l2_job_position_live') }}
)

select *
from final
