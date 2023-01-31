{{
  config(
    materialized = 'view',
    schema = 'jira_deel',
    tags = ['jira']
  )
}}

with issue_field_history as (
    select
        field_id,
        issue_id,
        time as field_updated_at,
        value,
        is_active,
        author_id,
        _fivetran_synced
    from {{ source('jira', 'issue_field_history') }}
),

issue_fields_that_matter as (
    select
        field_id,
        issue_id
    from issue_field_history
    where value is not null
    group by 1, 2
),

issue_field_history_that_matters as (
    select *
    from issue_field_history
    join issue_fields_that_matter using (issue_id, field_id)
)

select *
from issue_field_history_that_matters
