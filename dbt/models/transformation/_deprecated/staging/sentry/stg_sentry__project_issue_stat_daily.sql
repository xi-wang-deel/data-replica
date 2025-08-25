-- stg_sentry__project_issue_stat_daily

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
        index as project_issue_stat_daily_index,

        -- Booleans
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        _fivetran_synced,

        -- Semi-structured data
        twenty_four_hour as project_issue_stat_daily_24h

        -- Other

    from {{ source('sentry', 'project_issue_stat_daily') }}
    where _fivetran_deleted = false
)

select *
from final
