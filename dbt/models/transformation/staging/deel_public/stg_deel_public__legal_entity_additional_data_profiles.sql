-- stg_deel_public__legal_entity_additional_data_profiles.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['additionaldataid', 'profileid', 'type']) }} as unique_key,
        additionaldataid,
        profileid,
        type,
        createdat,
        updatedat,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('deel_public', 'legalentityadditionaldataprofiles') }}
    where
        _fivetran_deleted = false
)

select *
from final
