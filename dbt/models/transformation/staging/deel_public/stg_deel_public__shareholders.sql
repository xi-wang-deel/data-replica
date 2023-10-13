-- stg_deel_public__shareholders.sql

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
        id as shareholder_id,
        companyid as company_id,
        parentshareholderid as parent_shareholder_id,
        identityprofileid as identity_profile_id,
        -- Strings
        name,
        type,
        kyc as kyc_status,
        -- Numbers
        percentage,
        -- Booleans
        verified as is_verified,
        isblocked as is_blocked,
        entity as has_entity
        -- Dates
        -- Timestasmps
    from
        {{ source('deel_public', 'shareholders') }}
    where
        _fivetran_deleted = false
)

select *
from final
