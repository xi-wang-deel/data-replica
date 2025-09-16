-- stg_jira_deel__project

{{
  config(
    materialized = 'view',
    schema = 'jira_deel',
    tags = ['jira']
  )
}}

with final as (
    select
        -- IDs
        id,
        "projectCategory/id" as project_category_id,
        "lead/accountId" as lead_id,
        --permission_scheme_id,

        -- Strings
        key,
        projecttypekey as project_type_key,
        name,
        case
            when lower(name) in ('product-growth', 'growth-prod', 'growth (product)') then 'Growth'
            when lower(name) in ('product-integrations') then 'Integrations'
            else name
        end as project_name,
        description,

        -- Numerics
        -- Booleans
        -- Dates

        -- Timestamps
        flow_published_at::timestamp_tz as _fivetran_synced,
        flow_published_at::timestamp_tz as _record_synced_at,
        "_meta/op" = 'd' as _fivetran_deleted,
        "_meta/op" = 'd' as _record_deleted

        -- Semi-structured data


    from
        {{ source('jira_stream', 'projects') }}
)

select *
from final
