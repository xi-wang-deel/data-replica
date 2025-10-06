-- stg_ddd_l2__ben_l2_beneficiary_live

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
        id as benefit_beneficiary_id,

        -- IDs
        _transaction_id as transaction_id,
        worker_id,
        contract_benefit_id,
        _id,
        group_id,
        organization_id,

        -- Strings
        name,
        _version as version,
        _source_table as source_table,
        beneficiary_type,
        _source_schema as source_schema,
        address_line,
        zip_code,
        state,
        benefit_percent,
        city,

        -- Numerics

        -- Booleans

        -- Dates
        date_of_birth,

        -- Timestamps
        _source_ts_ms as source_system_timestamp,
        _processing_timestamp as processing_timestamp

        -- Semi-structured data

        -- Other

    from {{ source('ddd_l2', 'ben_l2_beneficiary_live') }}
)

select *
from final
