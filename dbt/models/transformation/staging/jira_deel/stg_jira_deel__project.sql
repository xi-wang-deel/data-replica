-- stg_jira_deel__project.sql

{{
  config(
    materialized = 'view',
    schema = 'jira_deel',
    tags = ['jira']
  )
}}

with final as (
    select
        id,
        project_category_id,
        lead_id,
        permission_scheme_id,
        key,
        project_type_key,
        name,
        case
            when lower(name) in ('product-growth', 'growth-prod', 'growth (product)') then 'Growth'
            when lower(name) in ('product-integrations') then 'Integrations'
            else name
        end as project_name,
        description,
        _fivetran_deleted,
        _fivetran_synced
    from
        {{ source('jira', 'project') }}
)

select *
from final
