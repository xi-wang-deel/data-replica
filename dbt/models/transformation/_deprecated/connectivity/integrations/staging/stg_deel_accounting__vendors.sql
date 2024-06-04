-- stg_deel_accounting__vendors.sql

{{ config(
    materialized = 'view',
    schema = 'deel_accounting',
    tags = ['hourly'],
    enabled = false
) }}

-- DEPRECATED, DO NOT USE!
with final as (

    select
        id::varchar as vendor_id,
        integrationid::varchar as accounting_integration_id,
        reference as profile_id,
        nullif(replace("GROUP", 'team:', ''), '') as team_id,
        providerid as provider_id,
        trim(name) as vendor_name,
        currency,
        data,
        _fivetran_synced as fivetran_synced_at
    from {{ source('deel_accounting', 'vendors') }}
    where _fivetran_deleted = false

)

select *
from final
