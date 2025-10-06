-- fact_looker_dashboard_element_fields.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_internal',
    tags = ['daily']
) }}

with explore_owner as (
    select *
    from {{ ref('stg_google_sheets_deel__looker_explores_documentation') }}
),

explore_labels as (
    select
        model_name,
        explore_name,
        explore_label,
        view_name,
        view_original_name,
        view_label,
        field_full_name
    from {{ ref('int_looker_model_explores_views_fields') }}
    {{ dbt_utils.group_by(n=7) }} --noqa
),

dashboard_visuals as (
    select *
    from {{ ref('int_looker_dashboards_visuals') }}
),

unnested_fields as ( --unnest query_fields and filter_fields
    select
        t.dashboard_id,
        t.dashboard_element_id,
        t.result_maker_query_id,
        t.query_id,
        t.query_model as model_name,
        t.query_explore as explore_name,
        t.element_title,
        field.value::string as field_full_name,
        filter.value as query_filters_value
    from
        dashboard_visuals as t,
        lateral flatten(input => t.query_fields) as field,
        lateral flatten(input => t.query_filters) as filter
),

unnested_filters as (--unnest  filter_fields key values
    select
        t.dashboard_id,
        t.dashboard_element_id,
        t.result_maker_query_id,
        t.query_id,
        t.model_name,
        t.explore_name,
        t.element_title,
        filter.key::string as field_full_name
    from unnested_fields as t,
        lateral flatten(input => t.query_filters_value) as filter

),

fields_union as (

    select

        dashboard_id,
        dashboard_element_id,
        result_maker_query_id,
        query_id,
        model_name,
        explore_name,
        element_title,
        field_full_name,
        'in_use' as field_usage_category
    from
        unnested_fields
    union all
    select

        dashboard_id,
        dashboard_element_id,
        result_maker_query_id,
        query_id,
        model_name,
        explore_name,
        element_title,
        field_full_name,
        'in_filter' as field_usage_category
    from
        unnested_filters
),

enriched_fields as (
    select
        t.dashboard_id,
        t.dashboard_element_id,
        t.result_maker_query_id,
        t.query_id,
        t.model_name,
        t.explore_name,
        t.element_title,
        t.field_full_name,
        t.field_usage_category,
        el.explore_label,
        el.view_name,
        el.view_original_name,
        el.view_label,
        eo.team_owner,
        eo.data_owner_email

    from fields_union as t
        left join explore_labels as el
            on
                t.model_name = el.model_name
                and t.explore_name = el.explore_name
                and t.field_full_name = el.field_full_name
        left join explore_owner as eo
            on
                t.model_name = eo.explore_model
                and t.explore_name = eo.explore_name
                and el.explore_label = eo.explore_label
)

select distinct
    {{ dbt_utils.generate_surrogate_key(['dashboard_id', 'dashboard_element_id', 'query_id', 'field_full_name', 'field_usage_category']) }} as pk,
    *
from enriched_fields
