{%- macro daily_snapshot(object_name, pk, start_point="created_at") -%}(
{%- if not pk -%}
    {{ exceptions.raise_compiler_error(
        "Oops.. daily_snapshot() requires passing the PK as an argument. 
        E.g. daily_snapshot('table_name', 'table_id')"
        ) 
    }}
{% endif %}

select *,
    {{ start_point }}::date as valid_from,
    dbt_valid_from::date as valid_to,
    'hist snapshot' as source
from {{ ref(object_name) }} 
qualify row_number() over (partition by {{ pk }} order by dbt_valid_from) = 1

union all
select *,
    dbt_valid_from::date as valid_from,
    ifnull(dbt_valid_to::date, current_date()) as valid_to,
    'snapshot' as source
from {{ ref(object_name) }} 
where
    deleted_at is null
    and _fivetran_deleted = false
qualify row_number() over (partition by dbt_valid_from::date, {{ pk }} order by dbt_valid_from desc) = 1
order by {{ pk }}
){% endmacro %}