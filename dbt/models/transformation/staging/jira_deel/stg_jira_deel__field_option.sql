-- stg_jira_deel__field_option

{{
  config(
    materialized = 'view',
    schema = 'jira_deel',
    tags = ['jira']
  )
}}

{#with final as (
    select
        -- IDs
        id,
        optionid as parent_id,

        -- Strings
        value as field_option_name,

        -- Numerics
        -- Booleans
        -- Dates

        -- Timestamps
        "_meta/op" = 'd' as _record_deleted,
        flow_published_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data


    from
        {{ source('jira', 'field_option') }}
)

select *
from final#}

with final as (
    select
        -- IDs
        id,
        parent_id,

        -- Strings
        name as field_option_name,

        -- Timestamps
        false as _record_deleted,
        _fivetran_synced
    from
        {{ source('jira', 'field_option') }}
)

select *
from final