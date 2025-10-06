-- stg_ddd_l2__ats_l2_application_live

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
        id as application_id,

        -- IDs
        _id,
        job_id,
        _transaction_id as transaction_id,
        candidate_id,
        organization_id,

        -- Strings
        employment_type,
        _source_table as source_table,
        _source_schema as source_schema,
        _version as version,
        team,
        department,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        offered_at,
        _processing_timestamp as processing_timestamp,
        created_at,
        _source_ts_ms as source_system_timestamp,

        -- Semi-structured data
        locations,

        -- Other
        current_interview_plan_stage

    from {{ source('ddd_l2', 'ats_l2_application_live') }}
)

select *
from final
