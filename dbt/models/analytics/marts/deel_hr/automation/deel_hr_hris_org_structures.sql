-- deel_hr_hris_org_structures.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['deel_hr', 'hourly'],
    )
}}

with final as (
    select
        hris_org_structure_id,
        organization_id,
        external_id,
        org_structure_name,
        org_structure_type,
        are_roles_enabled,
        is_multiselect,
        created_at,
        updated_at,
        _fivetran_synced
    from {{ ref('stg_deel_public__hris_org_structures') }}
)

select * from final
