-- stg_sentry__project_issue_seen_by_email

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
        {{ dbt_utils.generate_surrogate_key(['project_issue_id', 'id', 'project_issue_seen_by_id']) }} as pk,

        -- IDs
        id as project_issue_seen_by_email_id,
        project_issue_id,
        project_issue_seen_by_id,

        -- Strings
        email as project_issue_seen_by_email,

        -- Numerics

        -- Booleans
        _fivetran_deleted,
        is_verified,

        -- Dates

        -- Timestamps
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('sentry', 'project_issue_seen_by_email') }}
    where _fivetran_deleted = false
)

select *
from final
