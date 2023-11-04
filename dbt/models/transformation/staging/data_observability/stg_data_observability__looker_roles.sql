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
            when role_name = 'admin' then 100
            when role_name = 'sub_admin' then 100
            when role_name = 'developer' then 64.61
            when role_name = 'user' then 37.50
            when role_name = 'edit dashboards' then 37.50
            when role_name = 'download permission' then 37.50
            when role_name = 'alternate_login' then 37.50
            when role_name = 'viewer' then 3.23
        end as role_price
    from {{ source('data_observability', 'looker_roles') }}
)

select *
from final
