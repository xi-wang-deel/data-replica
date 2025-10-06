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
        c.changed_at,
        c.changed_at::date as change_date,
        f.value::text as path_name,
        get(split(path_name, '.'), array_size(split(path_name, '.')) - 1)::text as field_name
    from
        {{ source('public', 'contract_changes') }} as c,
        lateral flatten(c.new_fields) as f
    group by 1, 2, 3, 4
),

updated as (
    select
        c.contract_id,
        c.changed_at,
        c.changed_at::date as change_date,
        f.value::text as path_name,
        get(split(path_name, '.'), array_size(split(path_name, '.')) - 1)::text as field_name
    from
        {{ source('public', 'contract_changes') }} as c,
        lateral flatten(c.updated_fields) as f
    group by 1, 2, 3, 4
),

combined as (
    select
        n.contract_id,
        n.change_date,
        n.changed_at,
        n.path_name,
        n.field_name,
        'new' as change_type
    from
        new as n
    union all
    select
        u.contract_id,
        u.change_date,
        u.changed_at,
        u.path_name,
        u.field_name,
        'update' as change_type
    from
        updated as u
)

select
    {{ dbt_utils.generate_surrogate_key(['combined.contract_id', 'combined.changed_at', 'combined.field_name', 'combined.change_type']) }}
        as unique_key,
    combined.contract_id,
    combined.change_date,
    combined.changed_at,
    combined.path_name,
    combined.field_name,
    combined.change_type
from combined
    left join {{ ref('int_contracts') }} as fc on combined.contract_id = fc.eor_employee_contract_id
where
    fc.contract_type = 'eor'
    and combined.path_name ilike 'additionalInfo.%'
