{% macro dimension_comparison(old_relation, new_relation, dimension, aggregation, field) %}

    {% set dimension_comparison_query %}

        with old_table as (
            select
                coalesce({{ dimension }}::text,'No Dimension Assigned') as {{ dimension}},
                round({{ aggregation }}({{ field }}), 0) as old_{{ field }}
            from {{ old_relation }}
            group by 1
        ),

        new_table as (
            select
                coalesce({{ dimension }}::text,'No Dimension Assigned') as {{ dimension}},
                round({{ aggregation }}({{ field }}), 0) as new_{{ field }}
            from {{ new_relation }}
            group by 1
        ),

        join_and_compare as (
            select
                *,
                round(coalesce(new_{{ field }}, 0) - coalesce(old_{{ field }}, 0), 0) as {{ field }}_diff
            from old_table
                left join new_table
                    using({{ dimension }})
            order by {{ field }}_diff desc, {{ dimension }} asc
        )

        select *
        from join_and_compare
        where {{ field }}_diff != 0
        order by abs({{ field }}_diff) desc
        limit 10

    {% endset %}

    {% set dimension_comparison_results = run_query(dimension_comparison_query) %}
    {{ return(dimension_comparison_results) }}

{% endmacro %}
