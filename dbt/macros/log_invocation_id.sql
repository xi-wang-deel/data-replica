{% macro log_invocation_id(is_starting=True) %}

    {%if is_starting %}
        {% do log('INFO Starting Execution for {\"invocation_id\": \"' ~ invocation_id ~ '\"}', info=true) %}
    {% else %}
        {% do log('INFO Finishing Execution for {\"invocation_id\": \"' ~ invocation_id ~ '\"}', info=true) %}
    {% endif %}

{% endmacro %}