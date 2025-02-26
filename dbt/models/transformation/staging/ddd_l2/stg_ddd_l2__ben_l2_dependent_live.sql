-- stg_ddd_l2__ben_l2_dependent_live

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
        id as benefit_dependent_id,

        -- IDs
        organization_id,
        contract_benefit_id,
        group_id,
        _transaction_id as transaction_id,
        worker_id,
        _id,

        -- Strings
        last_name,
        state,
        email,
        relation_type,
        gender,
        _source_schema as source_schema,
        social_security_number,
        _source_table as source_table,
        city,
        _version as version,
        address_line2,
        zip_code,
        address_line,
        first_name,

        -- Numerics

        -- Booleans
        is_full_time_student,

        -- Dates
        date_of_birth,

        -- Timestamps
        _processing_timestamp as processing_timestamp,
        _source_ts_ms as source_system_timestamp

        -- Semi-structured data

        -- Other

    from {{ source('ddd_l2', 'ben_l2_dependent_live') }}
)

select *
from final
