{%- macro current_snapshot(object_name) -%}
(select * from  {{ ref(object_name) }} where dbt_valid_to is null){% endmacro %}
