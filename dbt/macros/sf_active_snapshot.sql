{%- macro sf_active_snapshot(object_name) -%}
(select * from  {{ ref(object_name) }} where dbt_valid_to is null and is_deleted = false){% endmacro %}