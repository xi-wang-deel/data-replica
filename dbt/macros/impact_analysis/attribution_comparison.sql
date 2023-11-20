{% macro attribution_comparison(old_relation, new_relation, dimensions = []) %}

   {% set attribution_comparison_query %}

        with old_table as (
            select
                count(*) as count_records,
                {% for column in dimensions %}
                   count_if({{ column }} is not null) as count_records_with_{{ column }},
                   count_records_with_{{ column }} / nullif(count_records, 0) as pct_records_with_{{ column }}{{ ", " if not loop.last else "" }}
                {% endfor %}
            from {{ old_relation }}
        ),

        new_table as (
            select
                count(*) as count_records,
                {% for column in dimensions %}
                   count_if({{ column }} is not null) as count_records_with_{{ column }},
                   count_records_with_{{ column }} / nullif(count_records, 0) as pct_records_with_{{ column }}{{ ", " if not loop.last else "" }}
                {% endfor %}
            from {{ new_relation }}
        )

        select
            'new' as table_type,
            {% for column in dimensions %}
               round(pct_records_with_{{ column }} * 100, 1) || '%' as pct_records_with_{{ column }}{{ ", " if not loop.last else "" }}
            {% endfor %}
        from new_table
        union all
        select
            'old' as table_type,
            {% for column in dimensions %}
               round(pct_records_with_{{ column }} * 100, 1) || '%' as pct_records_with_{{ column }}{{ ", " if not loop.last else "" }}
            {% endfor %}
        from old_table

    {% endset %}

    {% set attribution_comparison_results = run_query(attribution_comparison_query) %}
    {{ return(attribution_comparison_results) }}

{% endmacro %}
