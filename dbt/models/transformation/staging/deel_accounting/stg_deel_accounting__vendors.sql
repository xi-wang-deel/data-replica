-- stg_deel_accounting__vendors.sql

{{ config(
    materialized = 'view',
    schema = 'deel_accounting',
    tags = ['hourly']
) }}

with final as (
    select
        id as vendor_id,
        integrationid as accounting_integration_id,
        providerid as provider_id,
        nullif(replace("GROUP", 'team:', ''), '') as team_id,
        name,
        reference,
        currency,
        data,
        _fivetran_synced
    from {{ source('deel_accounting', 'vendors') }} v
    where
        _fivetran_deleted = false
        and exists (select 1 as v from {{ ref('stg_deel_accounting__integrations') }} i where i.integration_id = v.integrationid)
)

select *
from final
