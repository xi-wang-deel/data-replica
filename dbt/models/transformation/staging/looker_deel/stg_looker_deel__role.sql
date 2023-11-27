-- stg_looker_deel__role.sql

{{
  config(
    materialized = 'view',
    schema = 'looker_deel',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        id as role_id,

        -- Strings
        lower(name) as role_name,

        -- Numbers
        case
            when role_name in ('admin', 'sub_admin', 'developer', 'edit dashboards') then 64.61
            when role_name in ('user') then 37.48
            when role_name in ('download permission', 'alternate_login', 'viewer') then 3.23
        end as role_price,

        -- Timestamps
        _fivetran_synced
    from {{ source('looker', 'role') }}
    where _fivetran_deleted = false
)

select *
from final
