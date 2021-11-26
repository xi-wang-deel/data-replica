{%- macro dbt_least(cols, dummy_val="'12/31/9000'") -%}

{%- if cols is not iterable and (cols is not string and cols is not mapping) -%}
    {{ exceptions.raise_compiler_error(
        "Oops.. dbt_least() takes a list of columns as (['col1', 'col2'], 'dummy_val')"
        ) 
    }}
{% endif %}

nullIf(least(
    {%- for col in cols -%}
        ifNull({{ col }}, {{ dummy_val }})
        
        {%- if loop.index != cols|length -%} , {% endif %}
    {% endfor %}
), {{ dummy_val }})

{% endmacro %}