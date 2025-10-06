-- stg_snowflake_public__roles.sql

{{
  config(
    materialized = 'view',
    schema = 'snowflake_public',
    tags = ['daily']
  )
}}

with final as (
    select
        role_id,
        role_instance_id,
        name as role_name,
        coalesce(role_type, 'SNOWFLAKE_INTERNALS') as role_type,
        comment as role_comment,
        owner as role_owner,
        owner_role_type,
        role_database_name,
        created_on,
        coalesce(deleted_on is null, false) as is_active,
        deleted_on
    from {{ source('snowflake_account_usage', 'roles') }}
)

select *
from final
