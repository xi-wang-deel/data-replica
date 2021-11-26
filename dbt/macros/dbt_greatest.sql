{%- macro dbt_greatest(cols, dummy_val="'1/1/1900'") -%}

{%- if cols is not iterable and (cols is not string and cols is not mapping) -%}
    {{ exceptions.raise_compiler_error(
        "Oops.. dbt_greatest() takes a list of columns as (['col1', 'col2'], 'dummy_val')"
        ) 
    }}
{% endif %}

nullIf(greatest(
    {%- for col in cols -%}
        ifNull({{ col }}, {{ dummy_val }})
        
        {%- if loop.index != cols|length -%} , {% endif %}
    {% endfor %}
), {{ dummy_val }})

{% endmacro %}