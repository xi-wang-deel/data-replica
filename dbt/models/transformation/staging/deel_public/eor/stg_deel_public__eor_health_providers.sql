-- stg_deel_public__eor_health_providers.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['eor_id', 'health_provider_id']) }} as unique_key,
        eor_id,
        health_provider_id,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('deel_public', 'eor_health_providers') }}
    where
        _fivetran_deleted = false
)

select *
from final
