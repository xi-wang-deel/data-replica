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
        createdat::timestamp_tz as created_at,
        updatedat::timestamp_tz as updated_at,
        "_meta/op" = 'd' as _fivetran_deleted,
        _record_merged_at::timestamp_tz as _fivetran_synced
    from {{ source('deel_public_stream', 'legalentityadditionaldataprofiles') }}
    where
        "_meta/op" != 'd'
)

select *
from final
