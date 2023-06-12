--stg_deel_mobility__companies.sql

{{ config(
    materialized = 'view',
    schema = 'deel_mobility',
    tags = ['hourly']
) }}

with final as (
    select
        --ids
        id as company_id,
        organization_id,

        --strings
        name as company_name,

        --timestamps
        created_at,
        updated_at,
        _fivetran_synced
    from {{ source('deel_mobility', 'companies') }}
    where _fivetran_deleted = false
)

select *
from final
