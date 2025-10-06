-- stg_deel_hr__employee_mappings.sql

{{ config(
    materialized = 'view',
    schema = 'deel_hr',
    tags = ['hourly'],
    enabled = false
) }}

-- DEPRECATED, DO NOT USE!
with final as (
    select
        id as employee_mapping_id,
        integrationid::text as hr_integration_id,
        providerid as provider_id,
        nullif(replace("GROUP", 'team:', ''), '') as team_id,
        name,
        reference,
        lastsync,
        createdat as created_at,
        updatedat as updated_at,
        _fivetran_synced
    from {{ source('deel_hr', 'employeemappings') }}
    where
        deletedat is null
        and _fivetran_deleted = false

)

select *
from final
