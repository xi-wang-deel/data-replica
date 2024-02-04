-- stg_deel_payroll_qa__flags.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_payroll_qa',
    tags = ['daily']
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
        created_at,
        updated_at,
        deleted_at

        -- Semi-structured data

    from {{ source('deel_payroll_qa', 'flags') }}
    where _fivetran_deleted = false
        and payroll_legal_entity_id not in ('70764', '86756', '85357', '84304', '84073', '79350', '73600', '68730', '62505', '95920', '96121', '44091', '55062')
        and {{ filter_out_test_entity_id('payroll_legal_entity_id') }}
)

select *
from final
