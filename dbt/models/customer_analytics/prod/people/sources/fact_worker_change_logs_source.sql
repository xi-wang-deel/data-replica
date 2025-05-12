-- fact_worker_change_logs_source.sql

{%- set config_params = dynamic_table_config(
    schema_name='ddd_people',
    tags_list=['ddd_dynamic', 'worker_change_logs'],
    target_lag_value='5 minutes'
) -%}

{{ config(**config_params) }}

with inputs as (
    select
        *,
        date_trunc(month, changed_at) as month
    from {{ ref('dt_ddd_int_worker_profile_org_structures') }}

    union all

    select
        *,
        date_trunc(month, changed_at) as month
    from {{ ref('dt_ddd_int_worker_profile_worker_relations') }}

    union all

    select
        *,
        date_trunc(month, changed_at) as month
    from {{ ref('dt_ddd_int_worker_profile_employment_changes') }}

    union all

    select
        *,
        date_trunc(month, changed_at) as month
    from {{ ref('dt_ddd_int_worker_profile_addresses') }}

    union all

    select
        *,
        date_trunc(month, changed_at) as month
    from {{ ref('dt_ddd_int_worker_profile_custom_fields') }}

    union all

    select
        *,
        date_trunc(month, changed_at) as month
    from {{ ref('dt_ddd_int_worker_profile_key_fields') }}
)

select
    {{ dbt_utils.generate_surrogate_key(['worker_profile_id', 'organization_id', 'category', 'field_name', 'old_value', 'new_value', 'changed_at']) }}
        as unique_key,
    worker_profile_id as deel_people_id,
    organization_id,
    category,
    field_name,
    old_value,
    new_value,
    changed_at,
    month
from inputs
group by all
