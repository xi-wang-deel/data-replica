{% macro impact_analysis(object_type, pr_number) %}
-- dbt run-operation impact_analysis --args '{object_type: contract}'
-- dbt run-operation impact_analysis --args '{object_type: revenue}'

    -- ----------------------------------
    -- Prepare target tables to perform QC checks against
    -- ----------------------------------

    {% set target_tables = [
        ('revenue','analytics', 'dbt_revenue', 'fact_revenues'),
        ('contract','analytics', 'dbt_contracts', 'dim_contracts'),
        ('marketing','analytics', 'dbt_marketing', 'attribution'),
        ('core_daily','analytics', 'dbt_core', 'fact_organization_daily'),
        ('core_monthly','analytics', 'dbt_core', 'fact_organization_monthly')
    ] %}

    -- Run check on object_type argument, provide error message with argument options
    {% if not object_type in ['contract', 'revenue', 'marketing', 'core_daily', 'core_monthly'] %}
        {{ print('\033[31m[FAILED]\033[0m Something is wrong, please check your macro arguments. We accept \033[33mrevenue\033[0m, \033[33mmarketing\033[0m, \033[33mcontract\033[0m, \033[33mcore_daily\033[0m, and \033[33mcore_monthly\033[0m as arguments.') }}
    {% endif %}

    -- ----------------------------------
    -- Create original and tested relations
    -- (loop through target tables, account for optional PR db argument)
    -- ----------------------------------
    {%- set original_relation = [] %}
    {%- set tested_relation = [] %}

    {% for target in target_tables %}

        {% if object_type == target.0 %}
            -- Set old relation
            {%- set original_relation_string = (target.1 | upper) ~ '.' ~ (target.2 | upper) ~ '.' ~ (target.3 | upper) -%}
            -- Set new relation
            {% if pr_number|string|length > 0 %}
                {%- set tested_relation_string = ('pr' ~ pr_number|string ~ '_' ~ target.1 | upper) ~ '.' ~ (target.2 | upper) ~ '.' ~ (target.3 | upper) -%}
            {% else %}
                {%- set tested_relation_string = ref(target.3) -%}
            {% endif %}
            -- Append Results
            {{ original_relation.append(original_relation_string|string) }}
            {{ tested_relation.append(tested_relation_string|string) }}

        {% endif %}

    {% endfor %}

    -- PREVIEW tables that are being compared
    {{ print('\nModels that are being compared:' ~ '\n - Original: ' ~ original_relation.0 ~ '\n - Modified: ' ~ tested_relation.0 ~ '\n') }}

    -- ----------------------------------
    -- Define helper macro arguments for each type of check
    -- ----------------------------------
    {% set monthly_macro_arguments = [
        ('revenue','revenue_date', 'month', 'sum', 'revenue_in_usd'),
        ('contract', "coalesce(activated_at, '1990-01-01')", 'month', 'count', 'contract_id'),
        ('marketing', 'touched_at', 'month', 'sum', 'prospect_multiplier')
    ] %}

    {% set dimension_macro_arguments = [
        ('revenue','revenue_stream_id', 'sum', 'revenue_in_usd'),
        ('contract', 'contract_type', 'count', 'contract_id'),
        ('marketing', 'utm_medium', 'sum', 'prospect_multiplier')
    ] %}

    {% set attribution_macro_arguments = [
        ('revenue', 'organization_id', 'contract_id', 'account_owner_id'),
        ('contract', 'organization_id', 'team_id', 'worker_profile_id'),
        ('marketing', 'prospect_id', 'touchpoint_id', 'utm_medium')
    ] %}

    {% set core_macro_arguments = [
        ('core_daily', 'date_comparison_daily', 'month'),
        ('core_daily', 'dimension_comparison', 'business_unit'),
        ('core_monthly', 'date_comparison_monthly', 'month'),
        ('core_monthly', 'dimension_comparison', 'business_unit')
    ] %}

    -- ----------------------------------
    -- Run a for loop around our specified arguments
    -- Use our helper macros to apply each query with the correct arguments
    -- ----------------------------------
    {% for target in target_tables %}

        {% if object_type == target.0 %}

            -- ----------------------------------
            -- Run monthly comparison helper macro
            -- ----------------------------------
            {% for monthly_argument in monthly_macro_arguments %}

                {% if object_type == monthly_argument.0 %}

                    {% set date_month_comparison_results = date_comparison(original_relation.0, tested_relation.0, monthly_argument.1, monthly_argument.2, monthly_argument.3, monthly_argument.4) %}

                    {% if date_month_comparison_results|length > 0 %} -- check if output contains difference
                        {{ print('\033[33m[WARNING]\033[0m Top 10 [' ~ monthly_argument.2 ~ ']s with the highest difference in ' ~ monthly_argument.3 ~ ' of ' ~ monthly_argument.4 ~ ':' ~ '\n') }}
                        {% do date_month_comparison_results.print_table(max_rows = none, max_columns = none, max_column_width = 100) %}
                    {% else %}
                        {{ print('\033[32m[SUCCESS]\033[0m All ' ~ monthly_argument.2 ~' groups align!') }}
                    {% endif %}

                    {% do print('\n') %}

                {% endif %}
            {% endfor %}

            -- ----------------------------------
            -- Run dimension helper macro
            -- ----------------------------------
            {% for dimension_argument in dimension_macro_arguments %}

                {% if object_type == dimension_argument.0 %}

                    {% set dimension_comparison_results = dimension_comparison(original_relation.0, tested_relation.0, dimension_argument.1, dimension_argument.2, dimension_argument.3) %}

                    {% if dimension_comparison_results|length > 0 %} -- check if output contains difference
                        {{ print('\033[33m[WARNING]\033[0m Top 10 [' ~ dimension_argument.1 ~ ']s with highest difference in ' ~ dimension_argument.2 ~ ' of ' ~ dimension_argument.3 ~ ':' ~ '\n') }}
                        {% do dimension_comparison_results.print_table(max_rows = none, max_columns = none, max_column_width = 100) %}
                    {% else %}
                        {{ print('\033[32m[SUCCESS]\033[0m All ' ~ dimension_argument.1 ~' groups align!') }}
                    {% endif %}

                    {% do print('\n') %}

                {% endif %}

            {% endfor %}

            -- ----------------------------------
            -- Run attribution helper macro
            -- ----------------------------------
            {% for attribution_argument in attribution_macro_arguments %}

                {% if object_type == attribution_argument.0 %}

                    {% set attribution_comparison_results = attribution_comparison(original_relation.0, tested_relation.0, [attribution_argument.1, attribution_argument.2, attribution_argument.3]) %}

                    {{ print('Attribution summary for ' ~ attribution_argument.0 ~ ' models. We check for attribution across the following fields: [' ~ attribution_argument.1 ~ '], [' ~ attribution_argument.2 ~ '], [' ~ attribution_argument.3 ~ '] \n') }}

                    {% do attribution_comparison_results.print_table(max_rows = none, max_columns = none, max_column_width = 100) %}
                    {% do print('\n') %}

                {% endif %}

            {% endfor %}

            -- ----------------------------------
            -- Run core comparison helper macro
            -- ----------------------------------
            {% for core_argument in core_macro_arguments %}

                {% if object_type == core_argument.0 %}

                    {% set core_model_comparison_results = core_model_comparison(original_relation.0, tested_relation.0, core_argument.1, core_argument.2) %}

                    {% if core_model_comparison_results|length > 0 %} -- check if output contains difference
                        {{ print('\033[33m[WARNING]\033[0m There are differences in some [' ~ core_argument.2 ~ '] aggregations for our [' ~ target.3 ~ '] modeling.\n') }}
                        {% do core_model_comparison_results.print_table(max_rows = none, max_columns = none, max_column_width = 100) %}
                    {% else %}
                        {{ print('\033[32m[SUCCESS]\033[0m All [' ~ core_argument.2 ~'] aggregations align for [' ~ target.3 ~ '] modeling!') }}
                    {% endif %}

                    {% do print('\n') %}

                {% endif %}
            {% endfor %}

        {% endif %}

    {% endfor %} -- close for loop for running helper macros

{% endmacro %}
