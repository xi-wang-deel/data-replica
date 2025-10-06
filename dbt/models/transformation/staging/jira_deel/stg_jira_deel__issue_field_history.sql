-- stg_jira_deel__issue_field_history.sql

{{
  config(
    materialized = 'table',
    schema = 'jira_deel',
    tags = ['jira']
  )
}}

with issue_field_history as (
    select
        lower(field_id) as field_id, -- using lower alters value 'lastViewed'
        issue_id,
        time as field_updated_at,
        value,
        is_active,
        author_id,
        _fivetran_synced
    from
        {{ source('jira', 'issue_field_history') }}
),

issue_fields_that_matter as (
    select
        field_id,
        issue_id
    from
        issue_field_history
    where value is not null
    group by 1, 2
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['ifh.issue_id', 'ifh.field_id', 'ifh.field_updated_at']) }} as unique_key,
        ifh.field_id,
        ifh.issue_id,
        ifh.author_id,

        -- Strings
        ifh.value,

        -- Numerics

        -- Booleans
        ifh.is_active,

        -- Dates

        -- Timestamps
        ifh.field_updated_at,
        ifh._fivetran_synced

    from
        issue_field_history as ifh
        inner join issue_fields_that_matter as ifm
            on
                ifh.issue_id = ifm.issue_id
                and ifh.field_id = ifm.field_id
)

select *
from final
