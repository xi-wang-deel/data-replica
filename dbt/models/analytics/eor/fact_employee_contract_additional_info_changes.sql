{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["hourly", "eor"]
) }}

-- Newly added fields
with new as (
    select
        c.contract_id,
        c.changed_at::date as change_date,
        f.value::text as path_name,
        get(split(path_name, '.'), array_size(split(path_name, '.')) - 1)::text as field_name
    from
        {{ source('public', 'contract_changes') }} c,
        lateral flatten(c.new_fields) f
    group by 1, 2, 3
),

updated as (
    select
        c.contract_id,
        c.changed_at::date as change_date,
        f.value::text as path_name,
        get(split(path_name, '.'), array_size(split(path_name, '.')) - 1)::text as field_name
    from
        {{ source('public', 'contract_changes') }} c,
        lateral flatten(c.updated_fields) f
    group by 1, 2, 3
),

combined as (
    select
        n.contract_id,
        n.change_date,
        n.path_name,
        n.field_name,
        'new' as change_type
    from
        new n
    union all
    select
        u.contract_id,
        u.change_date,
        u.path_name,
        u.field_name,
        'update' as change_type
    from
        updated u
)

select combined.*
from combined
left join {{ ref('fact_contracts') }} fc on fc.contract_id = combined.contract_id
where fc.contract_type = 'employee'
and combined.path_name ilike 'additionalInfo.%'

