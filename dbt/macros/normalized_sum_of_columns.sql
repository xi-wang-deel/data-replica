/*
This dbt macro takes three input parameters:
- columns (a list of column names),
- is_blocked_column (a boolean flag indicating whether the row/profile is blocked), 
- output_column_name (a string representing the output column name). 
The macro calculates the sum of the specified columns and normalizes the result 
between 0 and 1 based on the minimum and maximum values of the sum. 
If the is_blocked_column is true, it sets the output value to 1 (max risk);
otherwise, it calculates the normalized value and rounds it to two decimal places, 
assigning the result to the specified output_column_name.
*/

{% macro normalized_sum_of_columns(columns, is_blocked_column, output_column_name) %}
    {% set column_sum_expr = [] %}
    {% for column in columns %}
        {% set _ = column_sum_expr.append("coalesce(" ~ column ~ ", 0)") %}
    {% endfor %}
    
    {% set sum_expr = column_sum_expr | join(" + ") %}
    
    case
        when {{ is_blocked_column }} then 1.0
        else round(
            case
                when (max({{ sum_expr }}) over () - min({{ sum_expr }}) over ()) = 0 then 0
                else ({{ sum_expr }} - min({{ sum_expr }}) over ()) / (max({{ sum_expr }}) over () - min({{ sum_expr }}) over ())
            end,
            2
        )
    end as {{ output_column_name }}
{% endmacro %}