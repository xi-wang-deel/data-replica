-- dim_anon_report_organizations.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'extras',
    tags = ['hourly']
) }}

with final as (
    select

        -- IDs
        orgs.organization_id,
        org_mapping.deel_organization_id as organization_uuid,
        org_mapping.anon_report_organization_id,

        -- Strings
        org_mapping.name,
        org_mapping.organization_url,

        -- Booleans
        org_mapping.is_anonymous_report_enabled,

        -- Timestamps
        org_mapping.created_at,
        org_mapping.updated_at

    from {{ ref('stg_anon_report__anon_report_organizations') }} as org_mapping
    inner join {{ ref('stg_deel_public__organizations') }} as orgs
    on org_mapping.deel_organization_id = orgs.organization_uuid
)

select *
from final