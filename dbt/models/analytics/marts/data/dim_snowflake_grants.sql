-- dim_snowflake_grants.sql

{{
  config(
    materialized = 'table',
    schema = 'data_internal',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['daily']
  )
}}

with snowflake_grants as (
    select
        isg.grantee_name,
        'USER' as grantee_type,
        ua.disabled as is_grantee_disabled,
        isg.role_name,
        isg.granted_by,
        isg.granted_on
    from {{ ref('int_snowflake_grants') }} as isg
        inner join {{ ref('stg_snowflake_security_monitoring__users_active') }} as ua
            on isg.grantee_name = ua.name
    where
        isg.is_active = true
        -- This condition removes cases of role owners to help us to track roles with no assignees
        and (isg.grantee_name != isg.granted_by or isg.granted_by is null)
    union all
    select
        isg.grantee_name,
        'ROLE' as grantee_type,
        not r.is_active as is_grantee_disabled,
        isg.role_name,
        isg.granted_by,
        isg.granted_on
    from {{ ref('int_snowflake_grants') }} as isg
        inner join {{ ref('stg_snowflake_public__roles') }} as r
            on isg.grantee_name = r.role_name
    where
        isg.is_active = true
        -- This condition removes cases of role owners to help us to track roles with no assignees
        and (isg.grantee_name != isg.granted_by or isg.granted_by is null)
        -- This condition removes cases of roles that are managed by Snowflake
        and coalesce(r.role_owner, '') != 'SNOWFLAKE'
        and r.is_active = true
),

final as (
    select
        spr.role_id,
        spr.role_name,
        sug.grantee_name,
        sug.grantee_type,
        sug.is_grantee_disabled,
        spr.role_type,
        spr.role_owner,
        sug.granted_by,
        spr.created_on,
        spr.deleted_on,
        sug.granted_on
    from {{ ref('stg_snowflake_public__roles') }} as spr
        left join snowflake_grants as sug
            on spr.role_name = sug.role_name
    where spr.is_active = true
)

select
    {{ dbt_utils.generate_surrogate_key(['role_id', 'grantee_name', 'role_type', 'grantee_type']) }} as unique_key,
    *
from final
