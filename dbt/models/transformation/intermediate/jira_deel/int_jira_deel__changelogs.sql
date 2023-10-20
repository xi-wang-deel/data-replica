-- int_jira_deel__changelogs.sql

{{ config(
    materialized = 'table',
    schema = 'jira_deel',
    tags = ['jira']
) }}

with issue_field_history as ( -- noqa: PRS
    select *
    from {{ ref('stg_jira_deel__issue_field_history') }} -- noqa: PRS
),

issue as (
    select *
    from {{ ref('stg_jira_deel__issue') }}
    where _fivetran_deleted = false
),

status as (
    select *
    from {{ ref('stg_jira_deel__status') }}
),

status_category as (
    select *
    from {{ ref('stg_jira_deel__status_category') }}
),

field_option as (
    select *
    from {{ ref('stg_jira_deel__field_option') }}
),

field as (
    select *
    from {{ ref('stg_jira_deel__field') }}
),

user as (
    select *
    from {{ ref('stg_jira_deel__user') }}
),

issue_type as (
    select *
    from {{ ref('stg_jira_deel__issue_type') }}
),

final as (
    select distinct
        issues.issue_id,
        issues.created_at,
        field.field_name,
        status.name as status_update,
        field_history.field_updated_at,
        field_history.is_active as update_is_active,
        field_history.value as field_value_updated,
        field_option.field_option_name,
        ---dimension coalescing value names for all other miscellaneous fields that have a dedicated table
        coalesce(user2.user_name, status_category.name, issue_type.name) as field_misc_name,
        user1.user_name
    from
        issue as issues
        inner join issue_field_history as field_history
            on issues.issue_id = field_history.issue_id
        left join status as status
            on status.id = try_cast(field_history.value as int) -- use only numeric values
        left join field_option as field_option
            on cast(field_option.id as int) = try_cast(field_history.value as int) -- use only numeric values
        left join field as field
            on field_history.field_id = field.id
        left join user as user1
            on field_history.author_id = user1.id
        left join user as user2
            on field_history.value = user2.id
        left join status_category as status_category
            on
                status.status_category_id = status_category.id
                and field.field_name = 'Status'
        left join issue_type as issue_type
            on cast(issue_type.id as string) = cast(field_history.value as string)
)

select *
from final
