{%- macro date_snapshot(object_name, pk=None) -%}
{%- if not var('lookup_date') -%}
{{ active_snapshot(object_name) }}
{%- elif var('lookup_date') and not pk -%}
    {{ exceptions.raise_compiler_error(
        "Oops.. date_snapshot() requires passing the PK as an argument when the 'lookup_date' var is used. 
        E.g. date_snapshot('table_name', 'table_id')"
        ) 
    }}
{%- else -%}
{%- if execute -%}{{ log("Using Lookup date: " ~ var('lookup_date'), True) }}{% endif %}
(select * from  {{ ref(object_name) }} o where deleted_at is null and _fivetran_deleted = false and dbt_valid_from = (select max(dbt_valid_from) from {{ ref(object_name) }} i where o.{{ pk }} = i.{{ pk }} and i.dbt_valid_from <= '{{ var("lookup_date") }}'::timestamp)){% endif %}{% endmacro %}
