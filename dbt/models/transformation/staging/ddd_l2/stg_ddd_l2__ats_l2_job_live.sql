-- stg_ddd_l2__ats_l2_job_live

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
        id as job_id,
        -- IDs
        organization_id,
        _id,
        job_posting_ids,
        _transaction_id as transaction_id,
        created_by_hris_organization_user_id,

        -- Strings
        _version as version,
        title,
        team,
        _source_table as source_table,
        _source_schema as source_schema,
        status,
        interview_plan,
        closure_reason,
        department,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        _source_ts_ms as source_system_timestamp,
        created_at,
        _processing_timestamp as processing_timestamp,

        -- Semi-structured data
        locations,
        employment_types,

        -- Other
        compensation

    from {{ source('ddd_l2', 'ats_l2_job_live') }}
)

select *
from final
