-- stg_sentry__project_error_event_tag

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
        {{ dbt_utils.generate_surrogate_key(['project_error_event_id', 'value', 'key']) }} as pk,

        -- IDs
        project_error_event_id,

        -- Strings
        value as project_error_event_value,
        key as project_error_event_key,
        query as project_error_event_query,

        -- Numerics

        -- Booleans
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('sentry', 'project_error_event_tag') }}
    where _fivetran_deleted = false
)

select *
from final
