{% macro date_comparison(old_relation, new_relation, dimension, date_grouping, aggregation, field) %}

    {% set date_comparison_query %}

        with old_table as (
            select
                date_trunc({{ date_grouping }}, {{ dimension }}) as {{ date_grouping }},
                round({{ aggregation }}({{ field }}), 0) as old_{{ field }}
            from {{ old_relation }}
            group by 1
        ),

        new_table as (
            select
                date_trunc({{ date_grouping }}, {{ dimension }}) as {{ date_grouping }},
                round({{ aggregation }}({{ field }}), 0) as new_{{ field }}
            from {{ new_relation }}
            group by 1
        ),

        join_and_compare as (
            select
                *,
                round(coalesce(new_{{ field }}, 0) - coalesce(old_{{ field }}, 0), 0) as {{ field }}_diff
            from
                old_table
                full outer join new_table
                    using({{ date_grouping }})
            order by {{ date_grouping }} desc
        )

        select *
        from join_and_compare
        where {{ field }}_diff != 0
        order by abs({{ field }}_diff) desc
        limit 10

    {% endset %}

    {% set date_comparison_results = run_query(date_comparison_query) %}
    {{ return(date_comparison_results) }}

{% endmacro %}
