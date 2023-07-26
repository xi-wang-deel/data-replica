-- document_templates.sql
{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_framework',
    tags = ['daily']
) }}


with final as (
    select
        --IDs
        document_template_id,
        worker_document_requirement_id,
        organization_id,
        creator_id,
        template_id,

        -- Strings
        name,
        description,
        type,

        -- Timestamps
        updated_at,
        created_at,
        disabled_at
    from {{ ref('stg_deel_public__document_templates') }}
)


select *
from final
