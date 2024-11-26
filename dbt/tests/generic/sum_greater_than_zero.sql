-- this test will fail if the sum of the column is less than or equal to 0
-- useful for activity models to indiciate that the joins are not working correctly

{% test sum_greater_than_zero(model, column_name) %}
    select 1
    from {{ model }}
    having sum({{ column_name }}) <= 0
{% endtest %}