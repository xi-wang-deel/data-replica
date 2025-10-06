-- stg_deel_payroll_qa__flags.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_payroll_qa',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as flag_id,
        public_id,
        legal_entity_id,
        payroll_event_id,
        runs_id,
        eor_id,
        icp_id,
        contract_oid,

        -- Strings
        country,
        description as flag_description,
        experience_type as contract_type,
        flag_type,
        qa_type,
        employee_name,
        target,
        aggregator_alias,
        legal_entity_name,
        status as flag_status,


        -- Numerics
        -- Booleans

        -- Dates
        lock_date,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        deleted_at::timestamp_tz as deleted_at

        -- Semi-structured data

    from {{ source('deel_payroll_qa_stream', 'flags') }}
    where
        "_meta/op" != 'd'
        and {{ filter_out_test_entity_id('legal_entity_id') }}
)

select *
from final
