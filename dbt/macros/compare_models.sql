-- dbt run-operation compare_models --args '{database: analytics, schema: dbt_payments, model: payout_packages, pk: payout_package_id, exclude_columns: ["UPDATED_AT","CREATED_AT"]}'
-- dbt run-operation compare_models --args '{database: transformation, schema: dbt_success, model: int_vitally_churn_reasons, pk: vitally_churn_reasons_id]}'
-- To supplement the argument list as a YML use the following: dbt run-operation compare_models --args "$(cat ../compare_models_config.yml)"
    -- compare_models_config.yml should be outside of the dbt/ directory

{% macro compare_models(database, schema, model, pk, exclude_columns=[], renamed_columns={}) %}


    --this section is for testing the renamed column argument
    ----create a case statement to add in the column comparison where replace values with aliases values.
    ----line 52 - 54 introduces this usage in the column comparison
    {% set renamed_column_names_case = [] %}
    {% for key, value in renamed_columns.items() %}
        {% set renamed_case = 'when column_name = ' ~ "'" ~ (key | upper) ~ "'" ~ ' then ' ~ "'" ~ (renamed_columns[key] | upper) ~ "'" %}
        {% do renamed_column_names_case.append(renamed_case) %}
    {% endfor %}
    {% set test_case = renamed_column_names_case|join(' ') %}
    ------------------------------------------------------------


    -- Set production relation (ground truth)
    {%- set original_relation = adapter.get_relation(
          database = database,
          schema = schema,
          identifier = model) -%}

    -- Set development relation (refactored/modified)
    {% set tested_relation = ref(model) %}

    -- Standardize table names:
    {% set original_table_name = (original_relation.database | upper) ~ '.' ~ (original_relation.schema | upper) ~ '.' ~ (original_relation.identifier | upper) %}
    {% set tested_table_name = (tested_relation.database | upper) ~ '.' ~ (tested_relation.schema | upper) ~ '.' ~ (tested_relation.identifier | upper) %}

    {{ log(
          '\n\n' ~
          'Models that are being compared:' ~
          '\n - Original: ' ~ original_table_name ~
          '\n - Modified: ' ~ tested_table_name ~
          '\n',
          true
        ) }}

    -- Compare columns of the models if they are the same or not
    {{ log('\n\nColumn comparison of the models:\n', true) }}

    {% set column_comparison_sql %}
        with old_table as (
            select
                table_catalog as table_catalog_old,
                table_schema as table_schema_old,
                column_name as column_name_old,
                {% if renamed_columns|length > 0 %} -- add if statements to handle cases when we have aliased columns
                    case {{ test_case }} else column_name end as column_name_old_aliased,
                {% endif %}
                ordinal_position as ordinal_position_old,
                data_type as data_type_old
            from {{ original_relation.database }}.information_schema.columns
            where true
                and table_name ilike '{{ original_relation.identifier }}'
                {% if exclude_columns|length > 0 %}
                    and column_name not in ({% for col in exclude_columns %}'{{ col }}'{{ ", " if not loop.last else "" }}{% endfor %})
                {% endif %}
        ),

        new_table as (
            select
                table_catalog as table_catalog_new,
                table_schema as table_schema_new,
                column_name as column_name_new,
                ordinal_position as ordinal_position_new,
                data_type as data_type_new,
                concat(table_catalog_new,'.',table_schema_new,'.',column_name_new) as table_name_new
            from {{ tested_relation.database }}.information_schema.columns
            where true
                and table_name ilike '{{ tested_relation.identifier }}'
                {% if exclude_columns|length > 0 %}
                    and column_name not in ({% for col in exclude_columns %}'{{ col }}'{{ ", " if not loop.last else "" }}{% endfor %})
                {% endif %}
        ),

        joined_data as (
            select
                old_table.*,
                new_table.*
            from old_table
            full outer join new_table
                {% if renamed_columns|length > 0 %}  -- add if statements to handle cases when we have aliased columns
                    on old_table.column_name_old_aliased = new_table.column_name_new
                {% else %}
                    on old_table.column_name_old = new_table.column_name_new
                {% endif %}
        )

        select
            coalesce(column_name_old, column_name_new) as column_name,
            case
                when column_name_new is null and column_name_old is not null then 'Removed'
                when column_name_new is not null and column_name_old is null then 'Added'
                {% if renamed_columns|length > 0 %}  -- add if statements to handle cases when we have aliased columns
                    when column_name_new = column_name_old_aliased and column_name_new != column_name_old then 'Renamed'
                {% endif %}
                -- likely need to add something around treating renamed columns with different types...
                when column_name_new = column_name_old and data_type_new != data_type_old then 'Same name (but data type changed)'
                else 'Same'
            end as column_name_status,
            data_type_new,
            (ordinal_position_new - ordinal_position_old) = 0 as has_same_position
        from joined_data
        order by column_name_status
    {% endset %}

    {% set query_results = run_query(column_comparison_sql) %}

    {% do query_results.print_table(max_rows = none, max_columns = none) %}

    ------------------------------------------------------------------------------------------
    -- We need a list of matching columns with their data types
    -- The macro should iterate through them to list out all of them

    {% set column_name_lister_sql %}
        with old_table as (
            select
                table_catalog as table_catalog_old,
                table_schema as table_schema_old,
                column_name as column_name_old,
                ordinal_position as ordinal_position_old,
                data_type as data_type_old
            from {{ original_relation.database }}.information_schema.columns
            where true
                and table_name ilike '{{ original_relation.identifier }}'
                {% if exclude_columns|length > 0 %}
                    and column_name not in ({% for col in exclude_columns %}'{{ col }}'{{ ", " if not loop.last else "" }}{% endfor %})
                {% endif %}
        ),

        new_table as (
            select
                table_catalog as table_catalog_new,
                table_schema as table_schema_new,
                column_name as column_name_new,
                ordinal_position as ordinal_position_new,
                data_type as data_type_new,
                concat(table_catalog_new,'.',table_schema_new,'.',column_name_new) as table_name_new
            from {{ tested_relation.database }}.information_schema.columns
            where true
                and table_name ilike '{{ tested_relation.identifier }}'
                {% if exclude_columns|length > 0 %}
                    and column_name not in ({% for col in exclude_columns %}'{{ col }}'{{ ", " if not loop.last else "" }}{% endfor %})
                {% endif %}
        ),

        joined_data as (
            select
                old_table.*,
                new_table.*
            from old_table
            full outer join new_table
                on old_table.column_name_old = new_table.column_name_new
        ),

        matching_fields as (
            select
                column_name_new, data_type_new
            from joined_data
            where true
                and column_name_new = column_name_old
                and data_type_new = data_type_old
                --and data_type_new != 'FLOAT'
        )

        select *
        from matching_fields
    {% endset %}

    {% set column_names_with_data_types = run_query(column_name_lister_sql) %}

    ------------------------------------------------------------------------------------------
    -- Generate the list of the column names
    -- We'll be able to realias renamed columns here, or treat FLOATs differently than the rest

    {% set matching_column_names = [] %}
    -- chose not to add aliasing in this section as we join the column into a single string in the select statement
        -- appending the aliases fields seems easier in this current format (line 199 - 201 / 207 - 209)

    {% for row in column_names_with_data_types.rows %}
        {% set column_name = row[0] %}
        {% if column_name not in exclude_columns %}
            {% do matching_column_names.append(column_name) %}
        {% endif %}
    {% endfor %}

    ------------------------------------------------------------------------------------------
    -- Generate queries to compare records for exact match by set operations

    {% set compare_records_sql %}
        with old_table as (
            select
                {{ matching_column_names | join(', ') }} -- append renamed columns as orginal version
                {% for key, value in renamed_columns.items() %}
                   , {{ key }}
                {% endfor %}
            from {{ original_relation }}
        ),
        new_table as (
            select
                {{ matching_column_names | join(', ') }}
                {% for key, value in renamed_columns.items() %}
                   , {{ renamed_columns[key] }} as {{ key }}
                {% endfor %}
            from {{ tested_relation }}
        ),
        old_new_intersection as (
            select * from old_table
            intersect
            select * from new_table
        ),
        old_minus_new as (
            select * from old_table
            minus
            select * from new_table
        ),
        new_minus_old as (
            select * from new_table
            minus
            select * from old_table
        ),
        unioned_results as (
            select 'Full match ✅' as status, true as in_old, true as in_new, count(*) as count_of_rows from old_new_intersection
            union all
            select 'Only in original' as status, true as in_old, false as in_new, count(*) as count_of_rows from old_minus_new
            union all
            select 'Only in modified' as status, false as in_old, true as in_new, count(*) as count_of_rows from new_minus_old
        ),
        final as (
            select
                status,
                in_old,
                in_new,
                count_of_rows,
                round((ratio_to_report(count_of_rows) over ()) * 100.0, 2) as percent_of_total
            from unioned_results
        )
        select * from final
    {% endset %}

    {% set full_table_comparison_results = run_query(compare_records_sql) %}

    {{ log('\n\nRow-level comparison on entire table:\n', true) }}
    {% do full_table_comparison_results.print_table(max_rows = none, max_columns = none) %}
    {{ log("", true) }}

    ------------------------------------------------------------------------------------------
    -- Check if there is a full match between the models

    -- Compact setting by slicing

    ------------------------------------------------------------------------------------------
    -- Find out which fields are responsible for the difference
    -- Loop through all the columns with the PK to find violating fields

    {% set looping_matching_column_names = [] %} -- create a new matching columns set where we also append the renamed original columns

    {% for row in column_names_with_data_types.rows %}
        {% set column_name = row[0] %}
        {% if column_name not in exclude_columns %}
            {% do looping_matching_column_names.append(column_name) %}
        {% endif %}
    {% endfor %}
    {% if renamed_columns|length > 0 %} -- add in the renamed columns as original format
        {% for key, value in renamed_columns.items() %}
            {% do looping_matching_column_names.append(key | upper) %}
        {% endfor %}
    {% endif %}

    {% set full_table_records_only_in_original, full_table_records_only_in_modified = full_table_comparison_results.columns[3].values()[1:3] %}


    {% if full_table_records_only_in_original + full_table_records_only_in_modified == 0 %}
        {{ log("Models fully match!", true) }}
    {% else %}
        {{ log("Models don't match fully, continuing the search for vioaliting fields.", true) }}
        {% for field in looping_matching_column_names %}
            {% if field != (pk | upper) %} -- Comparison is CASE SENSITIVE!

                {% set compare_records_for_one_field %}
                    with old_table as (
                        select
                            {{ pk }},
                            {{ field }}

                        from {{ original_relation }}
                    ),
                    new_table as (
                        select
                            {{ pk }},
                            {% if renamed_columns|length > 0 %} -- if there are renamed columns present
                                {% for key, value in renamed_columns.items() %}
                                    {% if field == (key | upper) %} -- check if the current field matches a key in renamed columns
                                        {{ renamed_columns[key] }} as {{ key }} -- if it doesn print the alias
                                    {% endif %}
                                {% endfor %}
                            {% endif %}

                            {% if (field | lower) not in renamed_columns.keys() %} -- if the field is not in the renamed columns, print is as is
                                {{ field }}
                            {% endif %}
                            from {{ tested_relation }}
                    ),
                    old_new_intersection as (
                        select * from old_table
                        intersect
                        select * from new_table
                    ),
                    old_minus_new as (
                        select * from old_table
                        minus
                        select * from new_table
                    ),
                    new_minus_old as (
                        select * from new_table
                        minus
                        select * from old_table
                    ),
                    unioned_results as (
                        select 'Full match ✅' as status, true as in_old, true as in_new, count(*) as count_of_rows from old_new_intersection
                        union all
                        select 'Only in original' as status, true as in_old, false as in_new, count(*) as count_of_rows from old_minus_new
                        union all
                        select 'Only in modified' as status, false as in_old, true as in_new, count(*) as count_of_rows from new_minus_old
                    ),
                    final as (
                        select
                            status,
                            in_old,
                            in_new,
                            count_of_rows,
                            round((ratio_to_report(count_of_rows) over ()) * 100.0, 2) as percent_of_total
                        from unioned_results
                    )
                    select * from final
                {% endset %}

                {% set partial_table_comparison_results = run_query(compare_records_for_one_field) %}

                -- Only print it out if there are violations:
                {% set partial_table_records_only_in_original, partial_table_records_only_in_modified = partial_table_comparison_results.columns[3].values()[1:3] %}

                {% if partial_table_records_only_in_original + partial_table_records_only_in_modified > 0 %}

                    {{ log("\n\nTesting for the following column: \n" ~ field ~ ' - \033[31mFAILED\033[0m', true) }}

                    {% do partial_table_comparison_results.print_table(max_rows = none, max_columns = none) %}

                    {% set list_records_for_field_sql %}
                        with old_table as (
                            select
                                {{ pk }},
                                {{ field }}
                            from {{ original_relation }}
                        ),
                    new_table as (
                            select
                                {{ pk }},
                                {% if renamed_columns|length > 0 %}
                                    {% for key, value in renamed_columns.items() %}
                                        {% if field == (key | upper) %}
                                            {{ renamed_columns[key] }} as {{ key }}
                                        {% endif %}
                                    {% endfor %}
                                {% endif %}

                                {% if (field | lower) not in renamed_columns.keys() %}
                                    {{ field }}
                                {% endif %}
                            from {{ tested_relation }}
                        ),
                        old_minus_new as (
                            select * from old_table
                            minus
                            select * from new_table
                            limit 5
                        ),
                        new_minus_old as (
                            select * from new_table
                            minus
                            select * from old_table
                            limit 5
                        )
                        select 'Only in original' as record_status, * from old_minus_new
                        union all
                        select 'Only in modified' as record_status, * from new_minus_old;
                    {% endset %}

                    {% set violating_results_for_field = run_query(list_records_for_field_sql) %}

                    {% do violating_results_for_field.print_table(max_rows = none, max_columns = none, max_column_width = 100) %}
                {% else %}
                    {{ log("\n\nTesting for the following column: \n" ~ field ~ ' - \033[32mPASSED\033[0m', true) }}
                {% endif %}

            {% endif %}
        {% endfor %}
    {% endif %}

{% endmacro %}
