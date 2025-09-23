-- base_jira_deel__field_history.sql

{{ config(
    materialized = 'incremental',
    unique_key = 'unique_pk_id',
    on_schema_change = 'sync_all_columns',
    transient = false,
    strategy = 'delete+insert',
    schema = 'ops',
    tags = ['jira']
) }}

with issue_field_history as ( -- noqa: PRS
    select *
    from {{ ref('stg_jira_deel__issue_field_history') }} -- noqa: PRS
),

-- Incremental logic to only get issues that have had a change since last run
{% if is_incremental() %}
    issue_latest_change as (
        select issue_id
        from issue_field_history
        group by issue_id
        having max(field_updated_at) > (select max(t.field_updated_at) from {{ this }} as t)
    ),
{% endif %}

issue as (
    select *
    from {{ ref('stg_jira_deel__issue') }}
    where _fivetran_deleted = false
),

status as (
    select *
    from {{ ref('base_jira_deel__status') }}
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

joins as (
    select
        -- selecting the relevant fields from the joins
        field_history.unique_key,
        field_history.issue_id,
        author.id as author_id,
        field_history.field_id as field_id,
        author.user_name as author_name,
        field.field_name,
        field_history.value as field_value_raw,
        coalesce(
            field_option.field_option_name,
            status.status_name,
            user_inserted.user_name,
            issue_type.name,
            field_history.value
        ) as field_value_name,
        field_history.is_active as is_update_active,
        field_history.field_updated_at,

        -- create column for each assignee_id and status to be used in window calculations (not used further downstream)
        -- the reason for this is to make sure that updates that happen AT THE SAME TIME all have the correct group, user and status assigned
        iff(field_history.field_id = 'assignee', field_value_raw, null) as assignee_id_base,
        iff(field_history.field_id = 'status', field_value_raw, null) as status_id_base,
        iff(field_history.field_id = 'assignee', field_value_name, null) as assignee_name_base,
        iff(field.field_name = 'Team owning the request', field_value_name, null) as assigned_team_base,
        iff(field_history.field_id = 'issuetype', field_value_raw, null) as issue_type_id_base,

        -- window functions to calculate active values at time of change
        last_value(assignee_id_base ignore nulls)
            over (
                partition by field_history.issue_id
                order by field_history.field_updated_at asc, assignee_id_base asc rows between unbounded preceding and current row
            )
            as assigned_user_id,
        last_value(assignee_name_base ignore nulls)
            over (
                partition by field_history.issue_id
                order by field_history.field_updated_at asc, assignee_id_base asc rows between unbounded preceding and current row
            )
            as assigned_user_name,
        last_value(status_id_base ignore nulls)
            over (
                partition by field_history.issue_id
                order by field_history.field_updated_at asc, status_id_base asc rows between unbounded preceding and current row
            )
            as issue_status_id,
        last_value(issue_type_id_base ignore nulls)
            over (
                partition by field_history.issue_id
                order by field_history.field_updated_at asc, issue_type_id_base asc rows between unbounded preceding and current row
            )
            as issue_type_id,
        last_value(assigned_team_base ignore nulls)
            over (
                partition by field_history.issue_id
                order by field_history.field_updated_at asc, assigned_team_base asc rows between unbounded preceding and current row
            )
            as assigned_team_name,

        -- window functions for field name and value order
        rank()
            over (
                partition by field_history.issue_id, field_history.field_id
                order by field_history.field_updated_at asc
            ) as field_name_sequence_order_asc,
        rank()
            over (
                partition by field_history.issue_id, field_history.field_id
                order by field_history.field_updated_at desc
            ) as field_name_sequence_order_desc

    from
        -- Incremental logic to only get issues that have had a change since last run
        {% if is_incremental() %}
            issue_latest_change as latest_change
            inner join issue_field_history as field_history
                on latest_change.issue_id = field_history.issue_id
        {% else %}
            issue_field_history as field_history
        {% endif %}
        inner join issue as issues -- filter out fivetran deleted issues
            on field_history.issue_id = issues.issue_id
        left join field as field
            on field_history.field_id = field.id
        left join status as status
            on
                status.status_id = try_cast(field_history.value as int) -- use only numeric values
                and field_history.field_id = 'status'
        left join issue_type as issue_type
            on
                cast(issue_type.id as string) = cast(field_history.value as string)
                and field_history.field_id = 'issuetype'
        left join field_option as field_option
            on
                cast(field_option.id as int) = try_cast(field_history.value as int) -- use only numeric values
                and field_history.field_id not in ('status', 'issuetype', 'timespent')
        left join user as user_inserted
            on field_history.value = user_inserted.id
        left join user as author
            on field_history.author_id = author.id
),

final as (
    select

        --IDs
        joins.unique_key as unique_pk_id,
        joins.issue_id,
        joins.author_id,
        joins.field_id,
        joins.assigned_user_id,

        -- Strings
        joins.author_name,
        joins.field_name,
        joins.field_value_raw,
        joins.field_value_name,
        joins.assigned_user_name,
        status.status_category_name as issue_status_category,
        status.status_name as issue_status,
        issue_type.issue_type,
        issue_type.ops_sd_subcategory,
        joins.assigned_team_name,

        -- Numerics
        joins.field_name_sequence_order_asc,
        joins.field_name_sequence_order_desc,

        -- Booleans
        joins.is_update_active,
        -- Dates
        -- Timestamps
        joins.field_updated_at
        -- Semi-structured data

    from
        joins
        left join status
            on joins.issue_status_id::string = status.status_id::string
        left join issue_type
            on joins.issue_type_id::string = issue_type.id::string
)

select *
from final
