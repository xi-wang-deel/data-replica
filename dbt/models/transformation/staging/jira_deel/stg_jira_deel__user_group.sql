-- stg_jira_deel__user_group.sql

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
        {{ dbt_utils.generate_surrogate_key(['user_id', 'group_name']) }} as unique_key,
        user_id,

        -- Strings
        group_name,

        -- Numerics
        -- Booleans
        -- Dates

        -- Timestamps
        _fivetran_synced

        -- Semi-structured data


    from
        {{ source('jira', 'user_group') }}
)

select *
from final
