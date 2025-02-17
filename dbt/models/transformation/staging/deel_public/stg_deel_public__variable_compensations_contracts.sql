-- stg_deel_public__variable_compensations_contracts

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        variable_compensation_id,
        contract_id,
        id as variable_compensations_contracts_id,

        -- Strings

        -- Numerics

        -- Booleans
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('deel_public', 'variable_compensations_contracts') }}
    where _fivetran_deleted = false
)

select *
from final
