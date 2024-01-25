{% macro get_column_names_in_table(relation) %}

    {% set columns = adapter.get_columns_in_relation(relation) %}

    {% set column_name_list = [] %}

    {% for column in columns %}
    {% do column_name_list.append(column.column.lower()) %}
    {% endfor %}

    {{ column_name_list }}

    {% do return(column_name_list) %}

{% endmacro %}
