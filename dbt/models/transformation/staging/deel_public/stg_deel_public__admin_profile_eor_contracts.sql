-- stg_deel_public__admin_profile_eor_contracts.sql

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
        id as unique_key,
        eor_contract_id,
        admin_profile_id

    from {{ source('deel_public', 'admin_profile_eor_contracts') }}
    where _fivetran_deleted = false
)

select *
from final
