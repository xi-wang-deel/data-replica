-- stg_deel_public__equity_organization_agreements_hris_profiles.sql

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
        equity_organization_agreement_id,
        hris_profile_id,
        {{ dbt_utils.generate_surrogate_key(['equity_organization_agreement_id', 'hris_profile_id']) }} as unique_key
    from {{ source('deel_public', 'equity_organization_agreements_hris_profiles') }}
    where
        _fivetran_deleted = false
)

select *
from final
