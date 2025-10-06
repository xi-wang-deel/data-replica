-- stg_ddd_l2__ats_l2_job_posting_live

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
        id as job_posting_id,

        -- IDs
        _id,
        _transaction_id as transaction_id,
        organization_id,

        -- Strings
        _source_schema as source_schema,
        _source_table as source_table,
        status,
        _version as version,
        application_form_title,
        title,

        -- Numerics

        -- Booleans
        is_visible_on_career_page,

        -- Dates

        -- Timestamps
        _processing_timestamp as processing_timestamp,
        _source_ts_ms as source_system_timestamp

        -- Semi-structured data

        -- Other

    from {{ source('ddd_l2', 'ats_l2_job_posting_live') }}
)

select *
from final
