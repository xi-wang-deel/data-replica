-- int_jira_deel__changelogs.sql

{{ config(
    materialized = 'table',
    schema = 'jira_deel',
    tags = ['jira']
) }}

with issue_field_history as ( -- noqa: PRS
    select
        *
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
    select
        *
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
        ji.issue_id,
        ji.created_at,
        fi.field_name,
        st.name as status_update,
        ifh.field_updated_at,
        ifh.is_active as update_is_active,
        ifh.value as field_value_updated,
        fo.field_option_name,
        coalesce(u2.user_name, sc.name, it.name) as field_misc_name, ---dimension coalescing value names for all other miscellaneous fields that have a dedicated table
        u.user_name
    from
        issue_field_history as ifh
        inner join issue as ji
            on ji.issue_id = ifh.issue_id
        left join status as st
            on st.id = try_cast(ifh.value as int) -- use only numeric values
        left join field_option as fo
            on cast(fo.id as int) = try_cast(ifh.value as int) -- use only numeric values
        left join field as fi
            on fi.id = ifh.field_id
        left join user as u
            on u.id = ifh.author_id
        left join user as u2
            on u2.id = ifh.value
        left join status_category as sc
            on sc.id = st.status_category_id
            and fi.field_name = 'Status'
        left join issue_type as it
            on it.id::string = ifh.value::string
)

select *
from final
