-- stg_ddd_l2__ic_l2_contract_live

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
        id as contract_id,

        -- IDs
        creator_profile_id,
        group_id,
        contractor_profile_id,
        client_profile_id,
        _transaction_id as transaction_id,
        client_legal_entity_id,
        team_id,
        worker_hris_profile_id,
        worker_id,
        _id,
        organization_id,

        -- Strings
        seniority_name,
        timezone,
        _source_table as source_table,
        job_title_name,
        type,
        state,
        _source_schema as source_schema,
        _version as version,
        name,
        status,
        country,
        contractor_signature,
        description,
        client_signature,

        -- Numerics

        -- Booleans

        -- Dates
        start_date,
        completion_date,

        -- Timestamps
        client_signed_at,
        created_at,
        applied_termination_timestamp,
        contractor_signed_at,
        _processing_timestamp as processing_timestamp,
        completion_timestamp,
        _source_ts_ms as source_system_timestamp

        -- Semi-structured data

        -- Other

    from {{ source('ddd_l2', 'ic_l2_contract_live') }}
)

select *
from final
