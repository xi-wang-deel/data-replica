-- stg_sentry__project_issue_tag

{{
  config(
    materialized = 'view',
    schema = 'sentry',
    tags = ['daily'],
    enabled = false
  )
}}

with final as (
    select
        -- Primary Key
        {{ dbt_utils.generate_surrogate_key(['project_issue_id', 'organization_slug', 'name']) }} as pk,

        -- IDs
        project_issue_id,

        -- Strings
        organization_slug as project_issue_organization_slug,
        name as project_issue_tag_name,
        key as project_issue_tag_key,

        -- Numerics
        total_value as project_issue_tag_total_value,

        -- Booleans
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('sentry', 'project_issue_tag') }}
    where _fivetran_deleted = false
)

select *
from final
