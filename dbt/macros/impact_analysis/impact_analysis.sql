{% macro impact_analysis(object_type) %}
-- dbt run-operation impact_analysis --args '{object_type: contract}'
-- dbt run-operation impact_analysis --args '{object_type: revenue}'

-- Todo: templatize the switch for log/print when changing contract to revenue

    {% if object_type == 'revenue' %}

        -- Set old relation
        {%- set original_relation = adapter.get_relation(
              database = 'analytics',
              schema = 'dbt_revenue',
              identifier = 'fact_revenues') -%}

        -- Set new relation
        {% set tested_relation = ref('fact_revenues') %}

    {% elif object_type == 'contract' %}

        -- Set old relation
        {%- set original_relation = adapter.get_relation(
              database = 'analytics',
              schema = 'dbt_postgres_rds',
              identifier = 'fact_contracts') -%}

        -- Set new relation
        {% set tested_relation = ref('fact_contracts') %}

    {% else %}

        {{ print('\033[31m[FAILED]\033[0m Something is wrong, please check your macro arguments.') }}

    {% endif %}


    -- Standardize table names:
    {% set original_table_name = (original_relation.database | upper) ~ '.' ~ (original_relation.schema | upper) ~ '.' ~ (original_relation.identifier | upper) %}
    {% set tested_table_name = (tested_relation.database | upper) ~ '.' ~ (tested_relation.schema | upper) ~ '.' ~ (tested_relation.identifier | upper) %}

    {{ print('\nModels that are being compared:' ~ '\n - Original: ' ~ original_table_name ~ '\n - Modified: ' ~ tested_table_name ~ '\n') }}


    -------------------------
    -- Run Macro for Revenue Comparison
    -------------------------
    {% if object_type == 'revenue' %}

        -- ----------------------------------
        -- Compare revenue by month
        -- ----------------------------------
        {% set revenue_date_month_comparison_results = date_comparison(original_relation, tested_relation, 'revenue_date', 'month', 'sum', 'revenue_in_usd') %}

        {% if revenue_date_month_comparison_results|length > 0 %} -- warn about column testing and list columns skipped
            {{ print('\033[33m[WARNING]\033[0m Top 10 Months with the highest difference in sum of revenue:' ~ '\n') }}
            {% do revenue_date_month_comparison_results.print_table(max_rows = none, max_columns = none, max_column_width = 100) %}
        {% else %}
            {{ print('\033[32m[SUCCESS]\033[0m All months align!') }}
        {% endif %}

        {% do print('\n') %}


        -- ----------------------------------
        -- Compare by revenue stream
        -- ----------------------------------
        {% set revenue_stream_comparison_results = dimension_comparison(original_relation, tested_relation, 'revenue_stream_id', 'sum', 'revenue_in_usd') %}

        {% if revenue_stream_comparison_results|length > 0 %} -- warn about column testing and list columns skipped
            {{ print('\033[33m[WARNING]\033[0m Top 10 Revenue Streams with highest difference in sum of revenue:' ~ '\n') }}
            {% do revenue_stream_comparison_results.print_table(max_rows = none, max_columns = none, max_column_width = 100) %}
        {% else %}
            {{ print('\033[32m[SUCCESS]\033[0m All revenue streams align!') }}
        {% endif %}

        {% do print('\n') %}


        -- ----------------------------------
        -- Query for attribution comparison
        -- ----------------------------------
        {% set attribution_comparison_results = attribution_comparison(original_relation, tested_relation, ['organization_id', 'contract_id', 'account_owner_id']) %}

        {{ print('Attribution summary for revenue models. We check for contract, organization, and account_owner attribution:' ~ '\n') }}

        {% do attribution_comparison_results.print_table(max_rows = none, max_columns = none, max_column_width = 100) %}
        {% do print('\n') %}

    -------------------------
    -- Run Macro for Contract Comparison
    -------------------------
    {% elif object_type == 'contract' %}

        -- ----------------------------------
        -- Compare contracts by month
        -- ----------------------------------
        {% set activated_at_month_comparison_results = date_comparison(original_relation, tested_relation, "coalesce(activated_at, '1990-01-01')", 'month', 'count', 'contract_id') %}

        {% if activated_at_month_comparison_results|length > 0 %} -- warn about column testing and list columns skipped
            {{ print('\033[33m[WARNING]\033[0m Top 10 Months with the highest difference in count of contracts (using activated_at):' ~ '\n') }}
            {% do activated_at_month_comparison_results.print_table(max_rows = none, max_columns = none, max_column_width = 100) %}
        {% else %}
            {{ print('\033[32m[SUCCESS]\033[0m All months align!') }}
        {% endif %}

        {% do print('\n') %}


        -- ----------------------------------
        -- Compare by contract_type
        -- ----------------------------------
        {% set contract_type_comparison_results = dimension_comparison(original_relation, tested_relation, 'contract_type', 'count', 'contract_id') %}

        {% if contract_type_comparison_results|length > 0 %} -- warn about column testing and list columns skipped
            {{ print('\033[33m[WARNING]\033[0m Top 10 Contract Types with highest difference in count of contracts:' ~ '\n') }}
            {% do contract_type_comparison_results.print_table(max_rows = none, max_columns = none, max_column_width = 100) %}
        {% else %}
            {{ print('\033[32m[SUCCESS]\033[0m All contract types align!') }}
        {% endif %}

        {% do print('\n') %}


        -- ----------------------------------
        -- Query for attribution comparison
        -- ----------------------------------
        {% set attribution_comparison_results = attribution_comparison(original_relation, tested_relation, ['organization_id', 'team_id', 'contractor_profile_id']) %}

        {{ print('Attribution summary for contract models. We check for team, organization, and contractor_profile_id attribution:' ~ '\n') }}

        {% do attribution_comparison_results.print_table(max_rows = none, max_columns = none, max_column_width = 100) %}
        {% do print('\n') %}


    {% else %}

            {{ print('\033[31m[FAILED]\033[0m Something is wrong, please check your macro arguments.') }}

    {% endif %}

{% endmacro %}
