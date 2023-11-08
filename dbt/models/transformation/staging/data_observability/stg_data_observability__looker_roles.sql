-- stg_data_observability__looker_roles.sql

{{
  config(
    materialized = 'view',
    schema = 'data_observability',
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
        end as role_price
    from {{ source('data_observability', 'looker_roles') }}
)

select *
from final
