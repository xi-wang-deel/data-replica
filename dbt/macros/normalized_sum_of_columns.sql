/*
This dbt macro takes three input parameters:
- columns (a list of column names),
- output_column_name (a string representing the output column name),
- expression (a list of string expressions to give max score if met).
The macro calculates the sum of the specified columns and normalizes the result
between 0 and 1 based on the minimum and maximum values of the sum.
If the expression is true, it sets the output value to 1 (max risk);
otherwise, it calculates the normalized value and rounds it to two decimal places,
assigning the result to the specified output_column_name.
*/

{% macro normalized_sum_of_columns(columns, output_column_name, expressions=[]) %}
    /* Combine all column names into the statement */
    {% set column_sum_expr = [] %}
    {% for column in columns %}
        {% set _ = column_sum_expr.append("coalesce(" ~ column ~ ", 0)") %}
    {% endfor %}
    
    {% set sum_expr = column_sum_expr | join(" + ") %}
    
    /* Combine given expressions into a string */
    {% set condition_expr = [] %}
    {% for expr in expressions %}
        {% set _ = condition_expr.append("(" ~ expr ~ ")") %}
    {% endfor %}
    
    case
        {% if condition_expr %}
            {% set condition = condition_expr | join(" or ") %}
            when {{ condition }} then 1.0 /* If given expressions are met then give max risk score */
        {% else %}
            when false then 1.0  /* Default condition if no expressions are provided */
        {% endif %}
        /* Min/Max Normalization */
        else round(
            case
                when (max({{ sum_expr }}) over () - min({{ sum_expr }}) over ()) = 0 then 0
                else ({{ sum_expr }} - min({{ sum_expr }}) over ()) / (max({{ sum_expr }}) over () - min({{ sum_expr }}) over ())
            end,
            2
        )
    end as {{ output_column_name }}
{% endmacro %}