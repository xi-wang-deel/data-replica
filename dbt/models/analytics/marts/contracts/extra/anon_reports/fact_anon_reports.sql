-- fact_anon_reports.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'extras',
    tags = ['hourly']
) }}

with final as (
    select
        -- Primary Key

        -- IDs
        reports.anon_report_id,
        orgs.organization_id,
        org_mapping.deel_organization_id as organization_uuid,
        reports.anon_report_organization_id,
        reports.case_id,
        reports.category_id,

        -- Strings
        reports.status,
        reports.category,
        reports.recurrence_type,

        -- Dates
        reports.incident_date,

        -- Timestamps
        reports.created_at,
        reports.updated_at

    from {{ ref('stg_anon_report__anon_report_reports') }} as reports
    left join {{ ref('stg_anon_report__anon_report_organizations') }} as org_mapping
    on reports.anon_report_organization_id = org_mapping.anon_report_organization_id
    inner join {{ ref('stg_deel_public__organizations') }} as orgs
    on org_mapping.deel_organization_id = orgs.organization_uuid
)

select *
from final