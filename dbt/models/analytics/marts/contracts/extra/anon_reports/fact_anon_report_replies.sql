-- fact_anon_report_replies.sql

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
        replies.anon_report_reply_id,
        replies.anon_report_id,
        orgs.organization_id,
        org_mapping.deel_organization_id as organization_uuid,
        replies.anon_report_organization_id,
        replies.anon_report_case_manager_id,

        -- Strings
        replies.message_kind,

        -- Timestamps
        replies.created_at,
        replies.updated_at

    from {{ ref('stg_anon_report__anon_report_report_replies') }} as replies
    left join {{ ref('stg_anon_report__anon_report_organizations') }} as org_mapping
    on replies.anon_report_organization_id = org_mapping.anon_report_organization_id
    inner join {{ ref('stg_deel_public__organizations') }} as orgs
    on org_mapping.deel_organization_id = orgs.organization_uuid
)

select *
from final
