-- base_jira_deel__slas.sql

{{ config(
    materialized = 'table',
    schema = 'jira_deel',
    tags = ['jira']
) }}

{% set my_seed_customfield_sla_mapping_query %}
 select customfield_id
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

with int_jira_changelogs as (
    select
        issue_id,
        field_updated_at
    from
        {{ ref('base_jira_deel__field_history') }}
    where field_name = 'Status'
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
        field_history.value,
        field.field_name

    from
        {{ ref('stg_jira_deel__issue_field_history') }} as field_history -- noqa: PRS
        left join {{ ref('stg_jira_deel__field') }} as field
            on field_history.field_id = field.id
    where
        field_history.field_id in (
            {% for row in results_mapping_customfields_sla %}'{{ row[0] }}'{% if not loop.last %},{% endif %}
            {% endfor %}
        )
        and field_history.is_active = true
    group by 1, 2
),

slas as (
    select
        _slas.*,
        field_history.field_name as sla_name,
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
            on field_history.value::string = _slas.sla_id::string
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
        _slas.issue_id,
        _slas.sla_name,
        _slas.sla_start_time,
        _slas.sla_stop_time,
        _slas.is_sla_breached,
        _slas.sla_goal_duration_hs,
        _slas.sla_remaining_time_hs,
        _slas.elapsed_time_business_hs_open,
        _slas.elapsed_time_calendar_hs_open,
        _slas.is_sla_paused,
        _slas.sla_breached_at,
        after_breach.first_status_update_after_breach_at,
        after_breach.first_comment_after_breach_at,
        rank() over (partition by _slas.issue_id, _slas.sla_name order by _slas.sla_start_time asc) as sla_occurrence_order_asc,
        rank() over (partition by _slas.issue_id, _slas.sla_name order by _slas.sla_start_time desc) as sla_occurrence_order_desc,
        iff(sla_occurrence_order_asc = 1, true, false) as is_sla_first_occurrence,
        iff(sla_occurrence_order_desc = 1, true, false) as is_sla_last_occurrence,
        --filter_to_exclude_product_team_not_1st_interaction
        iff(_slas.sla_name = 'Initial product review' and sla_occurrence_order_desc != 1, true, false) as is_sla_to_be_filtered

    from
        slas as _slas
        left join first_status_update__and_comment_after_breach as after_breach
            on
                _slas.issue_id = after_breach.issue_id
                and _slas.sla_name = after_breach.sla_name
                and _slas.sla_breached_at = after_breach.sla_breached_at
)

select *
from final
where is_sla_to_be_filtered = false
