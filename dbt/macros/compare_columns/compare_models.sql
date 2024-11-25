-- To supplement the argument list as a YML use the following: dbt run-operation compare_models --args "$(cat ../compare_models_config.yml)"
    -- compare_models_config.yml should be outside of the dbt/ directory

{% macro compare_models(database, schema, model, dev_model, pk, row_limit, exclude_columns=[], renamed_columns={}) %}

    /* Set production relation (ground truth)
       Set development relation (refactored/modified)
       Standardize table naming convention */

    {%- set original_relation = adapter.get_relation(
          database = database,
          schema = schema,
          identifier = model) -%}

    {% set tested_relation = ref(dev_model) %}

    /* This section for setting the default row_limit value to 10 */

    {% if row_limit is none %}
        {% set row_limit = 10 %}
    {% endif %}

    /* Check for primary_key uniqueness in both tables */

    {% set pk_uniqueness_check_sql %}
        with original_pk_check as (
            select
                {{ pk }},
                count(*) as pk_count
            from {{ original_relation }}
            group by {{ pk }}
            having count(*) > 1
        ),
        tested_pk_check as (
            select
                {{ pk }},
                count(*) as pk_count
            from {{ tested_relation }}
            group by {{ pk }}
            having count(*) > 1
        )

        select
            'original' as table_name,
            {{ pk }} as primary_key,
            pk_count
        from original_pk_check
        union all
        select
            'tested' as table_name,
            {{ pk }} as primary_key,
            pk_count
        from tested_pk_check
    {% endset %}

    {% set pk_uniqueness_results = run_query(pk_uniqueness_check_sql) %}

    {% if pk_uniqueness_results.rows | length > 0 %}
        {% set duplicate_pks = pk_uniqueness_results.rows %}
        {{ exceptions.raise_compiler_error('[ERROR] Duplicate primary key values detected. Ensure primary keys are unique before proceeding.') }}
    {% endif %}

    /* This section is for cleaning the renamed_columns argument.
       In the case that there is a column exclusion in the source table, we will exclude the renamed column as well.
       After the list is refined, we create our case statements to alias */

    {%- set renamed_columns_cleaned = {} -%}
    {%- for key, value in renamed_columns.items() %}
        {%- if key not in exclude_columns -%}
            {%- set _ = renamed_columns_cleaned.update({key: value}) -%}
        {%- endif -%}
    {%- endfor -%}

    {%- set exclude_columns_cleaned = exclude_columns.copy() -%}
    {%- for key, value in renamed_columns.items() %}
        {%- if key in exclude_columns -%}
            {%- do exclude_columns_cleaned.append(value) -%}
        {%- endif -%}
    {%- endfor -%}

    {% set renamed_column_names_case = [] %}
    {% for key, value in renamed_columns_cleaned.items() %}
        {% set renamed_case = 'when column_name = ' ~ "'" ~ (key | upper) ~ "'" ~ ' then ' ~ "'" ~ (renamed_columns_cleaned[key] | upper) ~ "'" %}
        {% do renamed_column_names_case.append(renamed_case) %}
    {% endfor %}
    {% set test_case = renamed_column_names_case|join(' ') %}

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

    /* Compare columns of the models if they are the same or not */
    {{ log('\n\nColumn comparison of the models:\n', true) }}

    {% set column_comparison_sql %}
        with old_table as (
            select
                table_catalog as table_catalog_old,
                table_schema as table_schema_old,
                column_name as column_name_old,
                {% if renamed_columns_cleaned|length > 0 %} -- add if statements to handle cases when we have aliased columns
                    case {{ test_case }} else column_name end as column_name_old_aliased,
                {% endif %}
                ordinal_position as ordinal_position_old,
                data_type as data_type_old
            from {{ original_relation.database }}.information_schema.columns
            where true
                and table_name ilike '{{ original_relation.identifier }}'
                {% if exclude_columns_cleaned|length > 0 %}
                    and lower(column_name) not in ({% for col in exclude_columns_cleaned %}'{{ col }}'{{ ", " if not loop.last else "" }}{% endfor %})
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
                {% if exclude_columns_cleaned|length > 0 %}
                    and lower(column_name) not in ({% for col in exclude_columns_cleaned %}'{{ col }}'{{ ", " if not loop.last else "" }}{% endfor %})
                {% endif %}
        ),

        joined_data as (
            select
                old_table.*,
                new_table.*
            from old_table
            full outer join new_table
                {% if renamed_columns_cleaned|length > 0 %}  -- add if statements to handle cases when we have aliased columns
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
                {% if renamed_columns_cleaned|length > 0 %}  -- add if statements to handle cases when we have aliased columns
                    when column_name_new = column_name_old_aliased and column_name_new != column_name_old then 'Renamed'
                {% endif %}
                -- Todo: likely need to add something around treating renamed columns with different types...
                when column_name_new = column_name_old and data_type_new != data_type_old then 'Same name (but data type changed)'
                else 'Same'
            end as column_name_status,
            data_type_new,
            (ordinal_position_new - ordinal_position_old) = 0 as has_same_position
        from joined_data
        order by column_name_status
    {% endset %}

    {% set query_results = run_query(column_comparison_sql) %}

    {% do query_results.print_table(max_rows = none, max_columns = none, max_column_width = 100) %}



    /* We need a list of matching columns with their data types, however we also want to know which columns do not match to warn that they are not tested
       The macro should iterate through them to list out all of them */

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
                {% if exclude_columns_cleaned|length > 0 %}
                    and lower(column_name) not in ({% for col in exclude_columns_cleaned %}'{{ col }}'{{ ", " if not loop.last else "" }}{% endfor %})
                {% endif %}
        ),

        new_table as (
            select
                table_catalog as table_catalog_new,
                table_schema as table_schema_new,
                column_name as column_name_new,

                            {% if renamed_columns_cleaned|length > 0 %} -- add a section to output the aliased names from the renamed dictionary (used later in status column)
                                {% set aliased_case_list = [] %}
                                {% for key, value in renamed_columns_cleaned.items() %}
                                        {% set aliased_case_item = 'when column_name = ' ~ "'" ~ (renamed_columns_cleaned[key] | upper) ~ "'" ~ ' then ' ~ "'" ~ (key | upper) ~ "'" %}
                                        {% do aliased_case_list.append(aliased_case_item) %}
                                {% endfor %}
                                {% set aliased_case = aliased_case_list|join(' ') %}
                                case {{ aliased_case }} end as column_name_new_alias,
                            {% else %}
                                null as column_name_new_alias,
                            {% endif %}

                ordinal_position as ordinal_position_new,
                data_type as data_type_new,
                concat(table_catalog_new,'.',table_schema_new,'.',column_name_new) as table_name_new
            from {{ tested_relation.database }}.information_schema.columns
            where true
                and table_name ilike '{{ tested_relation.identifier }}'
                {% if exclude_columns_cleaned|length > 0 %}
                    and lower(column_name) not in ({% for col in exclude_columns_cleaned %}'{{ col }}'{{ ", " if not loop.last else "" }}{% endfor %})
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

        fields_with_testing_status as (
            select
                iff(column_name_new is not null, coalesce(column_name_old, column_name_new_alias, column_name_new), null) as column_name_new,
                data_type_new,
                case -- add status field to know which are matching, which have alias field, and which are skipped (used in warning message)
                    when column_name_new = column_name_old and data_type_new = data_type_old then 'match_and_tested'
                    when column_name_new_alias is not null then 'tested'
                    else 'skipped'
                end as status
            from joined_data
            where true
                and column_name_new is not null
                --and column_name_new = column_name_old
                --and data_type_new = data_type_old
                --and data_type_new != 'FLOAT'
        )

        select *
        from fields_with_testing_status
    {% endset %}

    {% set column_names_with_data_types = run_query(column_name_lister_sql) %}


    /* Generate the list of the column names
       We'll be able to alias renamed columns here, or treat FLOATs differently than the rest

       - chose not to add aliasing in this section as we join the column into a single string in the select statement
       - appending the aliases fields seems easier in this current format (line 199 - 201 / 207 - 209) */

    {% set matching_column_names = [] %}

    {% for row in column_names_with_data_types.rows %}
        {% if row[2] == 'match_and_tested' %}
            {% set column_name = row[0] %}
            {% if (column_name | lower) not in exclude_columns_cleaned %}
                {% do matching_column_names.append(column_name) %}
            {% endif %}
        {% endif %}
    {% endfor %}

    {% set tested_column_names = [] %} -- create an array of columns that were matching and tested due to alias change - this is the numerator for the warning percentage
    {% for row in column_names_with_data_types.rows %}
        {% if row[2] == 'tested' or row[2] == 'match_and_tested' %}
            {% set column_name = row[0] %}
            {% if (column_name | lower) not in exclude_columns_cleaned %}
                {% do tested_column_names.append(column_name) %}
            {% endif %}
        {% endif %}
    {% endfor %}

    {% set non_tested_column_names = [] %} -- grab non matching columns to warn user around columns not tested

    {% for row in column_names_with_data_types.rows %}
        {% if row[2] == 'skipped' %}
            {% set column_name = row[0] %}
            {% if (column_name | lower) not in exclude_columns_cleaned %}
                {% do non_tested_column_names.append(column_name) %}
            {% endif %}
        {% endif %}
    {% endfor %}

    {% if non_tested_column_names|length > 0 %} -- warn about column testing and list columns skipped
        {{ log(
            '\n\n' ~
            '\033[33m[WARNING]\033[0m ' ~ ((tested_column_names|length / (non_tested_column_names|length + tested_column_names|length))*100)|int(0) ~ '% of columns are tested.\n' ~
            '\033[33m[WARNING]\033[0m The following column(s) were NOT tested: ' ~ non_tested_column_names|join(', ')
        , true) }}
    {% else %}
        {{ log('\n\n\033[32m[SUCCESS]\033[0m ALL columns are tested.\n', true) }}
    {% endif %}


    /* Generate queries to compare records for exact match by set operations */

    {% set compare_records_sql %}
        with old_table as (
            select
                {{ matching_column_names | join(', ') }} -- append renamed columns as original version
                {% for key, value in renamed_columns_cleaned.items() %}
                   , {{ key }}
                {% endfor %}
            from {{ original_relation }}
        ),
        new_table as (
            select
                {{ matching_column_names | join(', ') }}
                {% for key, value in renamed_columns_cleaned.items() %}
                   , {{ renamed_columns_cleaned[key] }} as {{ key }}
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

    {{ log('\n\nRow-level comparison on entire table:\n', true) }} -- Check if there is a full match between the models
    {% do full_table_comparison_results.print_table(max_rows = none, max_columns = none) %}
    {{ log("", true) }}


    /* Find out which fields are responsible for the difference
       Loop through all the columns with the PK to find violating fields */

    {% set looping_matching_column_names = [] %} -- create a new matching columns set where we also append the renamed original columns

    {% for row in column_names_with_data_types.rows %}
        {% if row[2] == 'match_and_tested' %}
            {% set column_name = row[0] %}
            {% if (column_name | lower) not in exclude_columns_cleaned %}
                {% do looping_matching_column_names.append(column_name) %}
            {% endif %}
            {% endif %}
    {% endfor %}
    {% if renamed_columns_cleaned|length > 0 %} -- add in the renamed columns as original format
        {% for key, value in renamed_columns_cleaned.items() %}
            {% do looping_matching_column_names.append(key | upper) %}
        {% endfor %}
    {% endif %}

    {% set full_table_records_only_in_original, full_table_records_only_in_modified = full_table_comparison_results.columns[3].values()[1:3] %}


    {% if full_table_records_only_in_original + full_table_records_only_in_modified == 0 %}
        {{ log("\n\n\033[32m[SUCCESS]\033[0m Models fully match!", true) }}
    {% else %}
        {{ log("\n\n\033[33m[WARNING]\033[0m Models don't match fully, continuing the search for vioaliting fields.", true) }}

        {% set summary_results = [] %}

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
                            {% if renamed_columns_cleaned|length > 0 %} -- if there are renamed columns present
                                {% for key, value in renamed_columns_cleaned.items() %}
                                    {% if field == (key | upper) %} -- check if the current field matches a key in renamed columns
                                        {{ renamed_columns_cleaned[key] }} as {{ key }} -- if it doesnt print the alias
                                    {% endif %}
                                {% endfor %}
                            {% endif %}

                            {% if (field | lower) not in renamed_columns_cleaned.keys() %} -- if the field is not in the renamed columns, print is as is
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
                {% set partial_table_records_only_in_original, partial_table_records_only_in_modified = partial_table_comparison_results.columns[3].values()[1:3] %}

                {% if partial_table_records_only_in_original + partial_table_records_only_in_modified > 0 %}
                    {% set status = 'FAILED' %}
                {% else %}
                    {% set status = 'PASSED' %}
                {% endif %}

                -- Append detailed results to summary
                {% do summary_results.append({
                    'column_name': field,
                    'status': status,
                    'query': compare_records_for_one_field
                }) %}
            {% endif %}
        {% endfor %}

        -- Print Enhanced Summary Table with Colors:
        {{ log("\n\nSummary of Column Comparisons:", true) }}

        {% set sorted_summary_results = summary_results | sort(attribute='status') | reverse %}

        {% set table_header = "Column Name                     | Status" %}
        {% set table_border = "=" * table_header | length %}
        {% set separator = "-" * table_header | length %}

        {{ log(table_border, true) }}
        {{ log(table_header, true) }}
        {{ log(separator, true) }}

        -- Append each result with color formatting:
        {% for result in sorted_summary_results %}
            {% set column_name = result['column_name'] ~ (" " * (30 - result['column_name'] | length)) %}
            {% set status_color = "\033[32m[PASSED]\033[0m" if result['status'] == "PASSED" else "\033[31m[FAILED]\033[0m" %}
            {{ log(column_name ~ " | " ~ status_color, true) }}
        {% endfor %}

        {{ log(table_border, true) }}

        -- Print Preview Details for Failed Columns:
        {% for result in summary_results if result['status'] == 'FAILED' %}
            {{ log("\n\n\033[1m\033[31m[FAILED]\033[0m Column comparison for " ~ result['column_name'] ~ ", see details below:\n\033[0m", true) }}

            -- Log Aggregate Comparison Results
            {% set aggregate_comparison = run_query(result['query']) %}
            {% do aggregate_comparison.print_table(max_rows = none, max_columns = none) %}

            -- Query and Log Failing Records
            {% set list_records_for_field_sql %}
                with old_table as (
                    select
                        {{ pk }},
                        {{ result['column_name'] }}
                    from {{ original_relation }}
                ),
                new_table as (
                    select
                        {{ pk }},
                        {% if renamed_columns_cleaned|length > 0 %}
                            {% for key, value in renamed_columns_cleaned.items() %}
                                {% if result['column_name'] == (key | upper) %}
                                    {{ renamed_columns_cleaned[key] }} as {{ key }}
                                {% endif %}
                            {% endfor %}
                        {% endif %}

                        {% if (result['column_name'] | lower) not in renamed_columns_cleaned.keys() %}
                            {{ result['column_name'] }}
                        {% endif %}
                    from {{ tested_relation }}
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
                final as (
                    select 'Only in original' as record_status, * from old_minus_new
                    union all
                    select 'Only in modified' as record_status, * from new_minus_old
                )
                select *
                from final
                order by 2,1
                limit {{ row_limit }}
            {% endset %}

            {% set violating_results_for_field = run_query(list_records_for_field_sql) %}
            {{ log("\n\nPreview of Failing Records:", true) }}
            {% do violating_results_for_field.print_table(max_rows = none, max_columns = none, max_column_width = 100) %}
        {% endfor %}

    {% endif %}

{% endmacro %}
