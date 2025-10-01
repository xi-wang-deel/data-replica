-- int_contract_rate_codes.sql

{{
  config(
    materialized = 'table',
    unique_key = 'contract_rate_code_id',
    schema = 'payroll',
    tags = ['daily']
  )
}}

with contract_rate_codes as (
    select *
    from {{ ref('stg_deel_public_stream__contract_rate_codes') }}
),

rate_codes as (
    select *
    from {{ ref('stg_deel_public_stream__rate_codes') }}
),

final as (

    select
        -- IDs
        crc.contract_rate_code_id,
        crc.contract_id,
        crc.organization_id,
        rc.legal_entity_id,
        crc.rate_code_id,

        -- Strings
        rc.code,
        rc.label as rate_code_label,

        -- Numerics
        rc.rate,

        -- Booleans
        crc.is_contract_rate_code_active,
        crc.is_contract_rate_code_primary,

        -- Timestamps
        crc.created_at as contract_rate_created_at,
        crc.effective_date as contract_rate_effective_date,
        rc.created_at as rate_code_created_at

    from contract_rate_codes as crc
        inner join rate_codes as rc
            on crc.rate_code_id = rc.rate_code_id
)

select *
from final
