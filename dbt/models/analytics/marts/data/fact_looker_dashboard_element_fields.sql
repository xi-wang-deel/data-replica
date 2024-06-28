-- fact_looker_dashboard_element_fields.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'admin',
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
        t.query_model,
        t.query_explore,
        t.element_title,
        field.value::string as query_fields,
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
        t.query_model,
        t.query_explore,
        t.element_title,
        filter.key::string as query_fields
    from unnested_fields as t,
        lateral flatten(input => t.query_filters_value) as filter

),

enriched_dashboard_visuals as (
    select
        t.dashboard_id,
        t.dashboard_element_id,
        t.result_maker_query_id,
        t.query_id,
        t.query_model as model_name,
        t.query_explore as explore_name,
        t.element_title,
        t.query_fields as field_full_name,
        el.explore_label,
        el.view_name,
        el.view_original_name,
        el.view_label,
        eo.team_owner,
        eo.data_owner_email
    from unnested_filters as t
        left join explore_owner as eo
            on
                t.query_model = eo.explore_model
                and t.query_explore = eo.explore_name
        left join explore_labels as el
            on
                t.query_model = el.model_name
                and t.query_explore = el.explore_name
                and t.query_fields = el.field_full_name
),

final as (

    select

        dashboard_id,
        dashboard_element_id,
        result_maker_query_id,
        query_id,
        model_name,
        explore_name,
        element_title,
        field_full_name,
        explore_label,
        view_name,
        view_original_name,
        view_label,
        team_owner,
        data_owner_email,
        'in_use' as field_usage_category
    from
        enriched_dashboard_visuals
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
        explore_label,
        view_name,
        view_original_name,
        view_label,
        team_owner,
        data_owner_email,
        'in_filter' as field_usage_category
    from
        enriched_dashboard_visuals
)

select distinct
    {{ dbt_utils.generate_surrogate_key(['dashboard_id', 'dashboard_element_id', 'query_id', 'field_full_name', 'field_usage_category']) }} as pk,
    *
from final
