{% macro generate_feature_column(feature_points_column_name) %}
    {% set feature_column_name = feature_points_column_name | replace("points_", "") %}

    coalesce(history.{{ feature_points_column_name }}, 0) = 1
    and coalesce(history_day.{{ feature_points_column_name }}, 0) = 1
        as is_org_ongoing_adopter_of_{{ feature_column_name }}_day,

    coalesce(history.{{ feature_points_column_name }}, 0) = 1
    and coalesce(history_day.{{ feature_points_column_name }}, 0) = 0
        as is_org_new_adopter_of_{{ feature_column_name }}_day,

    coalesce(history.{{ feature_points_column_name }}, 0) = 0
    and coalesce(history_day.{{ feature_points_column_name }}, 0) = 1
        as is_org_churned_adopter_of_{{ feature_column_name }}_day,

    coalesce(history.{{ feature_points_column_name }}, 0) = 1
    and coalesce(history_week.{{ feature_points_column_name }}, 0) = 1
        as is_org_ongoing_adopter_of_{{ feature_column_name }}_week,

    coalesce(history.{{ feature_points_column_name }}, 0) = 1
    and coalesce(history_week.{{ feature_points_column_name }}, 0) = 0
        as is_org_new_adopter_of_{{ feature_column_name }}_week,

    coalesce(history.{{ feature_points_column_name }}, 0) = 0
    and coalesce(history_week.{{ feature_points_column_name }}, 0) = 1
        as is_org_churned_adopter_of_{{ feature_column_name }}_week,

    coalesce(history.{{ feature_points_column_name }}, 0) = 1
    and coalesce(history_month.{{ feature_points_column_name }}, 0) = 1
        as is_org_ongoing_adopter_of_{{ feature_column_name }}_month,

    coalesce(history.{{ feature_points_column_name }}, 0) = 1
    and coalesce(history_month.{{ feature_points_column_name }}, 0) = 0
        as is_org_new_adopter_of_{{ feature_column_name }}_month,

    coalesce(history.{{ feature_points_column_name }}, 0) = 0
    and coalesce(history_month.{{ feature_points_column_name }}, 0) = 1
        as is_org_churned_adopter_of_{{ feature_column_name }}_month,

{% endmacro %}

{% macro generate_golden_deel_history_features_columns() %}

{% set query_text %}
    select
        lower(column_name) as feature_points_column_name
    from {{ target.database }}.information_schema.columns
    where table_name = 'INT_GD_CSM_SCORING'
      and regexp_like(column_name, 'POINTS_.*')
    order by ordinal_position;
{% endset %}

{% set results = run_query(query_text) %}

{% if execute %}
{% set results_list = results.columns[0] %}
{% endif %}

{% for feature in results_list %}
{{ generate_feature_column(feature) }}
{% endfor %}

{% endmacro %}
