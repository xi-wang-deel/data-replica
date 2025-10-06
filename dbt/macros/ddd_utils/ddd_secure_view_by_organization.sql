{% macro ddd_secure_view_by_organization( model_name = "", filter_eor_columns = [], global_filter = '') %}

    {%- set columns = adapter.get_columns_in_relation(ref(model_name)) -%}

    {%- set final_columns = [] -%}

    {%- for column in columns -%}
        {%- set col_name = column.name -%}

        {%- if col_name | lower in filter_eor_columns | map('lower') | list -%}
            {# Apply EOR filter #}
            {%- set filtered_col = "iff(src.contract_type = 'eor' and src.organization_id != 'a791b0d2-a87a-4e81-89c8-36908f7bd193', null, src." ~ col_name ~ ") as " ~ col_name -%}
            {%- do final_columns.append(filtered_col) -%}

        {%- else -%}
            {# Simply select column #}
            {%- do final_columns.append('src.' ~ col_name) -%}
        {%- endif -%}
    {%- endfor -%}

with {{ ddd_security_cte_by_account(primary_id = "organization_id", sec_alias = "sec_cte") }}

select src.*
from {{ ref(model_name) }} as src
{{ ddd_inner_join_on_security_cte(join_key = "organization_id", left_alias = "src", sec_alias="sec_cte") }}
{%- if global_filter != '' -%}
    where {{global_filter}}
{%- endif -%}

{% endmacro %}
