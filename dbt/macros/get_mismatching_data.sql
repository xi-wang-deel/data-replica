{#
    Docs:

    get_mismatching_data:
        This macro returns a select statement to query rows that differ between two tables being compared. Inputs include:
            1) table_1 - Name or Ref of first CTE/table to be compared
            2) table_2 - Name or Ref of second CTE/table to be compared
            3) alias_1 - Alias of first CTE/table to be used in output
            4) alias_2 - Alias of second CTE/table to be used in output
            5) join_key - Join key used to join the two CTEs/tables
            6) column_list - List of columns to be compared. If blank, no specific columns are compared; only the rows presence in each table is compared
 #}

{% macro get_mismatching_data(table_1, table_2, alias_1, alias_2, join_key, column_list = []) %}

select
    coalesce(table_1.{{join_key}}, table_2.{{join_key}}) as {{join_key}},
    case
        when table_1.{{join_key}} is distinct from table_2.{{join_key}} then ['row_missing']
        else
            array_compact(
                array_distinct( [
                    {% for column in column_list %}
                        case when table_1.{{ column }} is distinct from table_2.{{ column }} then '{{ column }}' end
                        {%- if not loop.last %}, {%- endif %}
                    {% endfor %}
                ] )
            )
        end as mismatching_fields,
    table_1.{{join_key}} is not null as is_in_{{alias_1}},
    table_2.{{join_key}} is not null as is_in_{{alias_2}}
    {% for column in column_list %}
        ,table_1.{{ column }} as {{alias_1}}_{{ column }}
        ,table_2.{{ column }} as {{alias_2}}_{{ column }}
    {% endfor %}
from {{table_1}} as table_1
full outer join {{table_2}} as table_2
on table_1.{{join_key}} = table_2.{{join_key}}
where table_1.{{join_key}} is distinct from table_2.{{join_key}}
    {% for column in column_list %}
        or table_1.{{ column }} is distinct from table_2.{{ column }}
    {% endfor %}

{% endmacro %}
