-- stg_roots_engage_org__company_department.sql

{{ config(
    materialized = 'view',
    schema = 'roots_engage_org',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        uuid as engage_org_department_id,
        company_id,
        roots_uuid,

        -- Strings
        name,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        _fivetran_synced

    from {{ source('engage_org', 'org_companydepartment') }}
    where _fivetran_deleted = false
)

select *
from final
