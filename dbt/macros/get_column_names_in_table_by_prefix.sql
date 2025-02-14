{% macro get_column_names_in_table_by_prefix(relation, prefix) %}

    {% set columns = adapter.get_columns_in_relation(relation) %}

    {% set column_name_list = [] %}

    {% for column in columns %}
        {% set column_name = column.column.lower() %}
        {% if column_name.startswith(prefix.lower()) %}
            {% do column_name_list.append(column_name) %}
        {% endif %}
    {% endfor %}

    {{ column_name_list }}

    {% do return(column_name_list) %}

{% endmacro %}
