-- This macro takes a column name and table name and outputs a distinct set of values
-- from that column + table in a Jinja list

{%- macro distinct_cols(col_name, object_name) -%}

    {% set query_text %}
        select distinct {{col_name}}
        from  {{ ref(object_name) }}
    {% endset %}

    {% set query_results = run_query(query_text) %}

    {% set cname = query_results.columns[0].name %}

    {% set distinct_list = [] %}

    {% for row in query_results %}

      {% if row[cname] %}

        {% set distinct_list = distinct_list.append(row[cname]) %}

      {% endif %}

    {% endfor %}

    {{ return (distinct_list) }}

    {{ log(distinct_list, true) }}

{% endmacro %}
