{{
  config(
    materialized = 'table',
    schema = 'jira',
    tags = ['jira']
  )
}}

with issue_field_history as (
    select
        *
    from {{ ref('stg_jira_deel__issue_field_history') }}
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
)

select *
from final
