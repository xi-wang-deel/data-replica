-- int_snowflake_grants.sql

{{
  config(
    materialized = 'table',
    schema = 'data_internal',
    tags = ['daily', 'data_internal']
  )
}}

with final as (
    select
        unique_key,
        role_name,
        grantee_name,
        granted_by,
        granted_on,
        is_active,
        revoked_on
    from {{ ref('stg_snowflake_public__grants_to_users') }}
    union all
    select
        unique_key,
        role_name,
        grantee_name,
        granted_by,
        granted_on,
        is_active,
        revoked_on
    from {{ ref('stg_snowflake_public__grants_to_roles') }}
    -- Filter to consider on Listed Snowflake roles
    where grant_object in ('ROLE', 'INSTANCE_ROLE', 'DATABASE_ROLE', 'SERVICE_ROLE', 'APPLICATION_ROLE')
)

select *
from final
