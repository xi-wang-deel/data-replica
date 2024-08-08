-- stg_deel_verifications__background_check_packages.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_verifications',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Ids
        id as package_id,

        -- Strings
        name,
        provider,

        -- Numerics
        custom_price,

        -- Timestamps
        created_at,
        updated_at

    from {{ source('deel_verifications', 'background_check_packages') }}
    where _fivetran_deleted = false
)

select *
from final
