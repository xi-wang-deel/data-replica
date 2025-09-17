-- base_jira_deel__slas.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['jira']
) }}

{% set my_seed_customfield_sla_mapping_query %}
 select
     customfield_id,
     customfield_subcategories
 from {{ ref('stg_google_sheets_deel__jira_manual_mappings_customfields') }}
 where field_snowflake_name = 'sla_name'
{% endset %}

{% set results_customfields_sla = run_query(my_seed_customfield_sla_mapping_query) %}
{% if execute %}
    {% set results_mapping_customfields_sla = results_customfields_sla.rows.values() %}
{% else %}
        {% set results_mapping_customfields_sla = [] %}
    {% endif %}

{% set breached_at_sla_mapping = [
    ('Total Processing Time', 'TPT_Breached', 'tpt_breached_at'),
    ('Pending Requestor SLA', 'Pending_Requestor_Breached', 'pending_requestor_breached_at'),
    ('L3 Processing Time', 'l3-sla-breached', 'l3_sla_breached_at'),
    ('Time to first response', 'time_to_first_response_breached', 'time_to_first_response_breached_at'),
    ('Total Processing Time - GSC', 'total_processing_time_gsc_breached', 'total_processing_time_gsc_breached_at')
] %}

with

field_history as (
    select *
    from {{ ref('base_jira_deel__field_history') }}
),

int_jira_changelogs as (
    select
        issue_id,
        field_updated_at
    from
        field_history
    where field_name = 'Status'
),

assignees as (
    select *
    from field_history
    where field_name = 'Assignee'
),

breached_at_history as (
    {% set field_expressions = [] %}
    {% set where_clauses = [] %}
    {% for sla_name, breach_tag, field_name in breached_at_sla_mapping %}
        {% set expression = "min(iff(multi2.value = '" ~ breach_tag ~ "', multi2.time, null)) as " ~ field_name %}
        {% do field_expressions.append(expression) %}
        {% set where_clause = "'" ~ breach_tag ~ "'" %}
        {% do where_clauses.append(where_clause) %}
    {% endfor %}

    select
        multi2.issue_id,
        {{ field_expressions | join(',\n\t') }}

    from
        {{ ref('stg_jira_deel__issue_multiselect_history') }} as multi2
    where
        multi2.field_id in ('labels')
        and multi2.value in ({{ where_clauses | join(', ') }})
    group by 1
),

comments as (
    select
        id,
        issue_id,
        created
    from
        {{ ref('stg_jira_deel__comment') }}
),

issue_field_history as ( -- noqa: PRS
    select
        field_history.field_value_raw,
        field_history.field_name,
        -- macro below maps each SLA custom field to its assigned category from the gsheet
        case
            {% for row in results_mapping_customfields_sla %}
                -- when field_id = '{customfield_xxx}' then '{sla_category}'
                when field_history.field_id = '{{ row[0] }}' then '{{ row[1] }}'
            {% endfor %}
        end as sla_category

    from
        field_history as field_history -- noqa: PRS

    where
        field_history.field_id in (
            {% for row in results_mapping_customfields_sla %}'{{ row[0] }}'{% if not loop.last %},{% endif %}
            {% endfor %}
        )
        and field_history.is_update_active = true
    group by 1, 2, 3
),

slas as (
    select
        _slas.*,
        field_history.field_name as sla_name,
        field_history.sla_category,
        {% set case_statements = [] %}
        {% for sla_name, breach_tag, field_name in breached_at_sla_mapping %}
            {% set case_statement = "when field_history.field_name = '" ~ sla_name ~ "' then multiselect." ~ field_name %}
            {% do case_statements.append(case_statement) %}
        {% endfor %}
        case
            {% for case_statement in case_statements %}
                {{ case_statement }}
                {% if not loop.last %} {% endif %}
            {% endfor %}
        end as sla_breached_at

    from
        {{ ref('stg_jira_deel__sla') }} as _slas
        left join issue_field_history as field_history
            on field_history.field_value_raw::string = _slas.sla_id::string
        left join breached_at_history as multiselect
            on _slas.issue_id = multiselect.issue_id
),

first_status_update__and_comment_after_breach as (
    select
        _slas.issue_id,
        _slas.sla_name,
        _slas.sla_breached_at,
        min(changelogs.field_updated_at) as first_status_update_after_breach_at,
        min(comments.created) as first_comment_after_breach_at

    from
        slas as _slas
        left join int_jira_changelogs as changelogs
            on
                _slas.issue_id = changelogs.issue_id
                and _slas.sla_breached_at < changelogs.field_updated_at
        left join comments as comments
            on
                _slas.issue_id = comments.issue_id
                and _slas.sla_breached_at < comments.created
    where _slas.sla_breached_at is not null
    group by 1, 2, 3
),

final as (
    select
        -- IDs
        _slas.unique_key,
        _slas.issue_id,
        breach_assignee.field_value_raw::string as sla_breach_assignee_id,

        -- Strings
        _slas.sla_name,
        _slas.sla_category,
        breach_assignee.field_value_name as sla_breach_assignee_name,

        -- Numerics
        rank() over (partition by _slas.issue_id, _slas.sla_name order by _slas.sla_start_time asc) as sla_occurrence_order_asc,
        rank() over (partition by _slas.issue_id, _slas.sla_name order by _slas.sla_start_time desc) as sla_occurrence_order_desc,

        -- Booleans
        _slas.is_sla_paused,
        _slas.sla_breached_at,
        iff(sla_occurrence_order_asc = 1, true, false) as is_sla_first_occurrence,
        iff(sla_occurrence_order_desc = 1, true, false) as is_sla_last_occurrence,
        --filter_to_exclude_product_team_not_1st_interaction
        iff(_slas.sla_name = 'Initial product review' and sla_occurrence_order_desc != 1, true, false) as is_sla_to_be_filtered,

        -- Dates

        -- Timestamps
        _slas.sla_start_time,
        _slas.sla_stop_time,
        _slas.is_sla_breached,
        _slas.sla_goal_duration_hs,
        _slas.sla_goal_duration_seconds,
        _slas.sla_remaining_time_hs,
        _slas.elapsed_time_business_hs_open,
        _slas.elapsed_time_calendar_hs_open,
        _slas.elapsed_time_business_seconds_open,
        _slas.elapsed_time_calendar_seconds_open,
        after_breach.first_status_update_after_breach_at,
        after_breach.first_comment_after_breach_at

    from
        slas as _slas
        left join first_status_update__and_comment_after_breach as after_breach
            on
                _slas.issue_id = after_breach.issue_id
                and _slas.sla_name = after_breach.sla_name
                and _slas.sla_breached_at = after_breach.sla_breached_at

        left join assignees as breach_assignee
            on
                _slas.issue_id = breach_assignee.issue_id
                and _slas.sla_breached_at >= breach_assignee.field_updated_at

    -- qualify clause to get the latest assignee just before the sla breach time
    -- without this clause, we'd have multiple rows where the assignee changes between breaches
    qualify
        row_number() over (partition by _slas.unique_key order by breach_assignee.field_updated_at desc) = 1
)

select *
from final
where is_sla_to_be_filtered = false
