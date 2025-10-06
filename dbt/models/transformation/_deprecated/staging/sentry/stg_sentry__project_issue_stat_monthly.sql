-- stg_sentry__project_issue_stat_monthly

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
        {{ dbt_utils.generate_surrogate_key(['project_issue_id', 'index']) }} as pk,

        -- IDs
        project_issue_id,

        -- Strings

        -- Numerics
        index as project_issue_stat_monthly_index,

        -- Booleans
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        _fivetran_synced,

        -- Semi-structured data
        thirty_day as project_issue_stat_monthly_30d

        -- Other

    from {{ source('sentry', 'project_issue_stat_monthly') }}
    where _fivetran_deleted = false
)

select *
from final
