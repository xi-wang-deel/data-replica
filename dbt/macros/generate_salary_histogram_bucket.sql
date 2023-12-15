{% macro generate_salary_histogram_bucket(rate, fx_rate1, fx_rate2, month_scaling, d1,  d9) %}
{% set fx_rate1_value = fx_rate1 | float %}
    {% set fx_rate2_value = fx_rate2 | float %}

    {% if fx_rate1_value == 0 or fx_rate2_value == 0 %}
        {% set result = -1 %}  {# or any other value to indicate division by zero #}
    {% else %}
        {% set base_value = (rate | float / fx_rate1_value) * month_scaling * 12 %}
        {% set base_comparison = (d1 | float / fx_rate2_value) %}
        {% set range_multiplier = ((d9 | float / fx_rate2_value) - (d1 | float / fx_rate2_value)) / 10 %}

        {% for i in range(12) %}
            {% set threshold = base_comparison + (i * range_multiplier) %}
            {% if base_value <= threshold %}
                {% set result = i %}
                {% set result_found = true %}
                {% break %}
            {% endif %}
        {% endfor %}

        {% if not result_found %}
            {% if base_value <= (d9 | float / fx_rate2_value) %}
                {% set result = 10 %}
            {% elif base_value > (d9 | float / fx_rate2_value) %}
                {% set result = 11 %}
            {% endif %}
        {% endif %}
    {% endif %}

    {{ result }}
{% endmacro %}
