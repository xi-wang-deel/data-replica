{% macro active_snapshot(object_name) %}

(
    select *
    from 
        {{ ref(object_name) }}
    where
        dbt_valid_to is null
        and _fivetran_deleted = false
        and deleted_at is null
)

{% endmacro %}