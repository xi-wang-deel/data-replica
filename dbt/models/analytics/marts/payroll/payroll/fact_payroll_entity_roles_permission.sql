-- fact_payroll_entity_roles_permission.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['hourly']
) }}

with join_all as (
    select
        e.legal_entity_id,
        e.name as legal_entity_name,
        r.role_name,
        r.role_type,
        r.role_description,
        r.role_id,
        lep.profile_id,
        p.name as profile_name,
        lep.created_at as permission_created_at,
        lep.updated_at as permission_updated_at
    from {{ ref('stg_deel_public__legal_entities') }} as e
        left join {{ ref('stg_deel_public__legal_entity_profiles') }} as lep
            on e.legal_entity_id = lep.legal_entity_id
        left join {{ ref('stg_deel_public__roles') }} as r
            on lep.role_id = r.role_id
        left join {{ ref('stg_deel_public__profile') }} as p
            on lep.profile_id = p.profile_id
    where
        r.role_scope = 'ENTITY'
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['legal_entity_id','profile_id','role_id']) }} as unique_key,
        legal_entity_id,
        role_id,
        profile_id,
        -- Strings
        legal_entity_name,
        role_name,
        role_type,
        role_description,
        profile_name,
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        permission_created_at,
        permission_updated_at
        -- Semi-structured data
    from join_all
)

select *
from final
