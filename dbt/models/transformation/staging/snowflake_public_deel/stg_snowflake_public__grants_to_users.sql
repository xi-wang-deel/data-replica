-- stg_snowflake_public__grants_to_users.sql

{{
  config(
    materialized = 'view',
    schema = 'snowflake_public',
    tags = ['daily']
  )
}}

with final as (
    select
        role as role_name,
        grantee_name,
        granted_by,
        created_on as granted_on,
        coalesce(deleted_on is null, false) as is_active,
        deleted_on as revoked_on
    from {{ source('snowflake_account_usage', 'grants_to_users') }}
    -- Qualify clause used to pick the latest grant of a role to a given grantee, specially in case of multiple grants and revokes
    qualify row_number() over (partition by role_name, grantee_name order by created_on desc) = 1
)

select
    {{ dbt_utils.generate_surrogate_key(['role_name', 'grantee_name']) }} as unique_key,
    *
from final
