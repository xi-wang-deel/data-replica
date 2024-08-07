{% macro core_model_comparison(old_relation, new_relation, type, detail) %}

    {% set fields = [
        ('sum', 'terminations_executed'),
        ('sum', 'csat_reviews_submitted'),
        ('sum', 'gmv_amount_usd_by_issue_date'),
        ('sum', 'saas_revenue_usd'),
        ('sum', 'zd_tickets_created')
    ] %}

    -- Run check on object_type argument, provide error message with argument options
    {% if not type in ['dimension_comparison', 'date_comparison_daily', 'date_comparison_monthly'] %}
        {{ print('\033[31m[FAILED]\033[0m Something is wrong, please check your macro arguments. We accept \033[33mdate_comparison_daily\033[0m, \033[33mdate_comparison_monthly\033[0m, and \033[33mdimension_comparison\033[0mas values for the \033[33mtype\033[0m argument.') }}
    {% endif %}


    {% set core_model_comparison_query %}

        with old_table as (
            select

                {% if type == 'date_comparison_daily' %}
                    date_trunc({{ detail }}, reporting_date) as {{ detail }},
                {% elif type == 'date_comparison_monthly' %}
                    date_trunc({{ detail }}, reporting_month) as {{ detail }},
                {% elif type == 'dimension_comparison' %}
                    {{ detail }},
                {% endif %}

                {% for field in fields %}
                    round({{ field.0 }}({{ field.1 }}), 0) as old_{{ field.1 }}
                    {% if not loop.last %}, {% endif %}
                {% endfor %}
            from {{ old_relation }}
            group by 1
        ),

        new_table as (
            select

                {% if type == 'date_comparison_daily' %}
                    date_trunc({{ detail }}, reporting_date) as {{ detail }},
                {% elif type == 'date_comparison_monthly' %}
                    date_trunc({{ detail }}, reporting_month) as {{ detail }},
                {% elif type == 'dimension_comparison' %}
                    {{ detail }},
                {% endif %}

                {% for field in fields %}
                    round({{ field.0 }}({{ field.1 }}), 0) as new_{{ field.1 }}
                    {% if not loop.last %}, {% endif %}
                {% endfor %}
            from {{ new_relation }}
            group by 1
        ),

        join_and_compare as (
            select
                *,
                {% for field in fields %}
                    round(coalesce(new_{{ field.1 }}, 0) - coalesce(old_{{ field.1 }}, 0), 0) as {{ field.1 }}_diff
                {% if not loop.last %}, {% endif %}
                {% endfor %}
            from
                old_table
                full outer join new_table
                    using({{ detail }})
        )

        select
            {{ detail }},
            {% for field in fields %}
                {{ field.1 }}_diff
            {% if not loop.last %}, {% endif %}
            {% endfor %}
        from join_and_compare
        where
            (
                {% for field in fields %}
                    abs({{ field.1 }}_diff) >= 10
                {% if not loop.last %}OR {% endif %}
                {% endfor %}
            )
        order by 1 desc

    {% endset %}

    {% set core_model_comparison_results = run_query(core_model_comparison_query) %}
    {{ return(core_model_comparison_results) }}

{% endmacro %}
