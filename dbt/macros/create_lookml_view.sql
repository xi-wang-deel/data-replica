--dbt run-operation create_lookml_view --args '{model_name: XXX}'
--dbt run-operation create_lookml_view --args '{model_name: XXX}' |pbcopy   ==> to get the ouput directly in clipboard
--dbt run-operation create_lookml_view --args '{model_name: XXX, owner: XXX, created_date: XXX, view_label:XXX}' |pbcopy
--persist_docs={"relation": true, "columns": true} ==> model configuration
{% macro create_lookml_view(model_name, alias='none', database='none', schema='none', view_label='none', owner = 'none', created_date = 'none') -%}

    {% set lookml_view=[] %}
    {% set relation=ref(model_name) %}

    {% if alias != 'none' %}
        {% set table_name = alias %}
    {% else %}
        {% set table_name = relation.identifier %}
    {% endif %}

    {% if database != 'none' %}
        {% set db_name = database %}
    {% else %}
        {% set db_name = relation.database %}
    {% endif %}

    {% if schema != 'none' %}
        {% set schema_name = schema %}
    {% else %}
        {% set schema_name = relation.schema %}
    {% endif %}

    {% if owner != 'none' %}
        {% set owner_name = owner %}
    {% else %}
        {% set query_user = "select current_user" %}
        {% set results_user = run_query(query_user) %}
        {% set owner_name = results_user.rows[0] %}
        {%- set owner_name=owner_name | replace('<agate.Row: (''', '')| replace(''')>', '') -%}
    {% endif %}

    {% if created_date != 'none' %}
        {% set created_date_at = created_date %}
    {% else %}
        {% set created_date_at =  run_started_at.strftime("%x") %}
    {% endif %}

    {% set updated_date_at = run_started_at.strftime("%x") %}

-- First, fetch the table description from Snowflake information schema
    {% set query = "select split_part(replace(replace(comment, CHAR(13),''), CHAR(10), ' '), 'Model Description:', 2) from " ~ db_name ~ ".information_schema.tables where table_schema = '" ~ schema_name | upper ~ "' and table_name = '" ~ table_name | upper ~ "'" %}
    {% set table_description_results = run_query(query) %}
    {% if execute %}
        {% set table_description = table_description_results.rows[0] %}
        {%- set table_description=table_description | replace('<agate.Row: (''', '') | replace(''')>', '') -%}
    {% else %}
        {% set table_description = [] %}
    {% endif %}

    -- First, fetch column descriptions from Snowflake information schema
    {% set query = "select comment from " ~ db_name ~ ".information_schema.columns where table_schema = '" ~ schema_name | upper ~ "' and table_name = '" ~ table_name | upper ~ "' order by ordinal_position" %}

    {% set results = run_query(query) %}
    {% if execute %}
        {% set results_descriptions = results.columns[0].values() %}
    {% else %}
        {% set results_descriptions = [] %}
    {% endif %}



    -- Next, create the view header
    {% do lookml_view.append('') %}
    {% do lookml_view.append('view: ' ~ table_name | lower ~ ' {') %}

    {% if view_label != 'none' %}

        {% set label = view_label %}
        {% do lookml_view.append('  label: "' ~ label ~ '"') %}

    {% endif %}
    -- Create sql reference
    {% do lookml_view.append('  sql_table_name: ') %}
    {% do lookml_view.append('   -- if dev -- dev_analytics.' ~ schema_name ~ '.' ~ relation.identifier) %}
    {% do lookml_view.append('   -- if prod -- analytics.' ~ schema_name ~ '.' ~ relation.identifier) %}
    {% do lookml_view.append('   ;;') %}

    -- Create view admin
        {% do lookml_view.append(
'
##################
#---VIEW ADMIN---#
##################
    ') %}
    {% do lookml_view.append('#{') %}
    {% do lookml_view.append('') %}
    {% do lookml_view.append('## Owner:' ~ owner_name ~ ' ;;') %}
    {% do lookml_view.append('## Created date:' ~ created_date_at ~  ';;') %}
    {% do lookml_view.append('## Updated date:' ~ updated_date_at ~  ';;') %}
    {% do lookml_view.append('## Description:' ~ table_description ~  ';;') %}
    {% do lookml_view.append('') %}
    {% do lookml_view.append('#}') %}

    -- Create sets placeholder
    {% do lookml_view.append(
'
##################
#------SETS------#
##################
    ') %}
    {% do lookml_view.append('#{') %}
    {% do lookml_view.append('') %}
    {% do lookml_view.append('  set: detail {') %}
    {% do lookml_view.append('    fields: [') %}
    {% do lookml_view.append('    ]') %}
    {% do lookml_view.append('  }') %}
    {% do lookml_view.append('') %}
    {% do lookml_view.append('#}') %}

    -- Create dimensions
    {% do lookml_view.append(
'
##################
#---DIMENSIONS---#
##################
    ') %}
    {% do lookml_view.append('#{') %}
    {% do lookml_view.append('') %}

    {%- set columns = adapter.get_columns_in_relation(relation) -%}

    {% set set_detail_fields=[] %}

    {% for column in columns %}

        {% set column_description = results_descriptions[loop.index - 1] %}
        {% if column_description is not none %}
            {% set description = column_description %}
        {% else %}
            {% set description = '' %}
        {% endif %}

        {% do set_detail_fields.append(column.name) %}

        {% set dimension_declaration = 'dimension: ' %}

        {% if 'num' in column.data_type | lower %}
            {% set dimension_type = 'number' %}
        {% elif 'bool' in column.data_type | lower %}
            {% set dimension_type = 'yesno' %}
        {% elif 'time' in column.data_type | lower %}
            {% set dimension_type = 'time' %}
            {% set dimension_declaration = 'dimension_group: ' %}
        {% elif 'date' in column.data_type | lower %}
            {% set dimension_type = 'date' %}
        {% else %}
            {% set dimension_type = 'string' %}
        {% endif %}

        {% do lookml_view.append('  ' ~ dimension_declaration ~ column.name | lower ~ ' {') %}
        {% do lookml_view.append('    type: ' ~ dimension_type) %}

        {% if dimension_declaration == 'dimension_group: ' %}
            {% do lookml_view.append('    timeframes: [') %}
            {% do lookml_view.append('      raw,') %}
            {% do lookml_view.append('      time,') %}
            {% do lookml_view.append('      date,') %}
            {% do lookml_view.append('      week,') %}
            {% do lookml_view.append('      month,') %}
            {% do lookml_view.append('      quarter,') %}
            {% do lookml_view.append('      year') %}
            {% do lookml_view.append('    ]') %}
        {% endif %}

        {% do lookml_view.append('    sql: ${TABLE}.' ~ column.name | lower ~ ' ;;') %}
        {% do lookml_view.append('    description: "' ~ description ~ '"') %}

        {% do lookml_view.append('  }') %}
        {% do lookml_view.append('') %}

    {% endfor %}

    {% do lookml_view.append('#}') %}

    -- Create measures
    {% do lookml_view.append(
'
##################
#----MEASURES----#
##################
    ') %}
    {% do lookml_view.append('#{') %}
    {% do lookml_view.append('') %}
    {% do lookml_view.append('  measure: count {') %}
    {% do lookml_view.append('    hidden: no') %}
    {% do lookml_view.append('    type: count') %}
    {% do lookml_view.append('    drill_fields: [detail*]') %}
    {% do lookml_view.append('  }') %}
    {% do lookml_view.append('') %}
    {% do lookml_view.append('#}') %}

    -- End of view file
    {% do lookml_view.append('') %}
    {% do lookml_view.append('}') %}

    {% if execute %}

        {% set joined = lookml_view | join ('\n') %}
        {{ log(joined, info=True) }}
        {% do return(joined) %}

    {% endif %}

{%- endmacro %}
