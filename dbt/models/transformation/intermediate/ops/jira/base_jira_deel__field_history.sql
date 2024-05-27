-- base_jira_deel__field_history.sql

{{ config(
    materialized = 'incremental',
    schema = 'jira_deel',
    tags = ['jira'],
    unique_key = 'unique_pk_id',
    on_schema_change='sync_all_columns',
    incremental_strategy = 'delete+insert'
) }}

with issue_field_history as ( -- noqa: PRS
    select *
    from {{ ref('stg_jira_deel__issue_field_history') }} -- noqa: PRS

    {% if is_incremental() %}

    -- this filter will only be applied on an incremental run
    -- (uses >= to include records arriving later on the same day as the last run of this model)
        where field_updated_at >= (select dateadd(day, -7, max(field_updated_at)) from {{ this }})

    {% endif %}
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
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['issues.issue_id', 'field_history.field_id', 'field_history.field_updated_at']) }} as unique_pk_id,
        issues.issue_id,
        author.id as author_id,
        field_history.field_id as field_id,

        -- Strings
        author.user_name as author_name,
        field.field_name,
        field_history.value as field_value_raw,
        coalesce(field_option.field_option_name, status.name, user_inserted.user_name, issue_type.name, field_history.value) as field_value_name,

        -- Numerics
        -- Booleans
        field_history.is_active as is_update_active,
        -- Dates
        -- Timestamps
        field_history.field_updated_at
        -- Semi-structured data

    from
        issue as issues
        inner join issue_field_history as field_history
            on issues.issue_id = field_history.issue_id
        left join field as field
            on field_history.field_id = field.id
        left join status as status
            on
                status.id = try_cast(field_history.value as int) -- use only numeric values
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
)

select
    final.*,
    -- Identify incremental records
    {% if is_incremental() -%} --noqa: disable=PRS
        'incremental'::text
    {%- else -%}
        'full'::text
    {%- endif %} as build_source
from final
