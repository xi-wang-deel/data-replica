{% macro least_qry(tbls, dummy_date) %}

-- {# Get the least column #}
least(
    {% for tbl_dict in tbls %}
        {% for tbl, has_delete_at in tbl_dict.items() %}
            -- {# Prep table alias #}
            {% if tbl != '' %}
                {% set table_name = tbl ~ '.' %}
            {% endif %}

            -- {# Add columns #}
            {% if has_delete_at %}
                ifNull( {{ table_name }}deleted_at, current_timestamp()),
            {% endif %}

            ifNull( {{ table_name }}dbt_valid_to, current_timestamp()),
            iff({{ table_name }}_fivetran_deleted = false, current_timestamp(), {{ table_name }}_fivetran_synced),

        {% endfor %}
    {% endfor %}

    -- {# Dummy value to close without a comma #}
    current_timestamp()
)

{% endmacro %}


{% macro stop_date(tbls) %}

-- {# Check input #}
{% if tbls and tbls[0] is not mapping %}
    {{ exceptions.raise_compiler_error(
        "Oops.. stop_date() takes a list of dics as [{'table_alias' : has_delted_at_column}] \nThis value is not valid: " ~ tbls
        ) 
    }}
{% endif %}

-- {# If no table is passed set dummy value #}
{% if not tbls %}
    {% set tbls = [{'': false}] %}
{% endif %}

-- {# Null if least = dummy_date #}
nullIf({{ least_qry(tbls, dummy_date) }}, current_timestamp())

{% endmacro %}