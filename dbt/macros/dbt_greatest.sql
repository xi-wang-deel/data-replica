{% macro dbt_greatest(cols) %}

{% if cols is not iterable and (cols is not string and cols is not mapping) %}
    {{ exceptions.raise_compiler_error(
        "Oops.. dbt_greatest() takes a list of columns as ['col1', 'col2']"
        ) 
    }}
{% endif %}

nullIf( greatest(
    {% for col in cols %}
        ifNull({{ col }}, '1/1/1900')
        
        {% if col != cols[-1] %} , {% endif %}

    {% endfor %}
), '1/1/1900')

{% endmacro %}