-- stg_deel_public__ic_contract_hiring_objectives.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as contract_hiring_objective_id,
        contract_id as ic_contract_id,

        -- Strings
        hiring_objective,
        additional_info as hiring_objective_details

    from {{ source('deel_public', 'ic_contract_hiring_objectives') }}
    where _fivetran_deleted = false
)

select *
from final
