-- stg_sentry__issue_event_tag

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
        {{ dbt_utils.generate_surrogate_key(['issue_event_id', 'key']) }} as pk,

        -- IDs
        issue_event_id,

        -- Strings
        key as issue_event_key,
        value as issue_event_value,
        query as issue_event_query,

        -- Numerics

        -- Booleans
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('sentry', 'issue_event_tag') }}
    where _fivetran_deleted = false
)

select *
from final
