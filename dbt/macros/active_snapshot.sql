{% macro active_snapshot(object_name) %}

    dbt_valid_to is null
    and _fivetran_deleted is null
        
        
    -- {# Check if the table has DELETED_AT #}
    {% set query %}
        select 1
        from 
            "{{ env_var('SNOWFLAKE_TRANSFORMATION_DB')|upper }}".information_schema.columns
        where 
            table_name = upper('{{ object_name }}')
            and column_name = 'DELETED_AT'
    {% endset %}

    -- {# run_query returns agate.Table (https://agate.readthedocs.io/en/1.6.1/api/table.html). #}
    {% if execute %}
        {% set results = run_query(query) %}

        {% if results %}
            and deleted_at is null
        {% endif %}

    {% endif %}

{% endmacro %}