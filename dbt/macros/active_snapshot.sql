{% macro active_snapshot(object_name) %}


-- {# Get table schema #}
{% set schema_query %}
    select table_schema
    from 
        "{{ env_var('SNOWFLAKE_TRANSFORMATION_DB') }}".information_schema.tables
    where 
        table_name = upper('{{ object_name }}')
{% endset %}

{% if execute %}
    {% set schema_results = run_query(schema_query) %}
    {% set schema = schema_results.columns[0].values()[0] %}

    {% if not schema %}
        {{ exceptions.warn("The snapshot name provided looks invalid: " ~ object_name) }}
    {% endif %}

{% endif %}
{% if schema %}
(
    select *
    from 
        {{ env_var('SNOWFLAKE_TRANSFORMATION_DB') }}.{{ schema }}.{{ object_name }}
    where
        dbt_valid_to is null
        and _fivetran_deleted is null
            
            
        -- {# Check if the table has DELETED_AT #}
        {% set query %}
            select 1
            from 
                "{{ env_var('SNOWFLAKE_TRANSFORMATION_DB') }}".information_schema.columns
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
)
{% else %}
    this_is_not_valid
{% endif %}

{% endmacro %}