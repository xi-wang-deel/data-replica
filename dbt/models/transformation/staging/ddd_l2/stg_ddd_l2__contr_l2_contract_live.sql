-- stg_ddd_l2__contr_l2_contract_live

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
        worker_id,
        _id,
        organization_id,
        _transaction_id as transaction_id,
        group_id,

        -- Strings
        status,
        job_title,
        _source_table as source_table,
        _source_schema as source_schema,
        employment_state,
        type,
        employment_country,
        seniority,
        _version as version,
        timezone,
        employment_type,
        name,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        start_date,
        last_day_of_work,
        creation_date,
        _processing_timestamp as processing_timestamp,
        end_date,
        _source_ts_ms as source_system_timestamp

        -- Semi-structured data

        -- Other

    from {{ source('ddd_l2', 'contr_l2_contract_live') }}
)

select *
from final
