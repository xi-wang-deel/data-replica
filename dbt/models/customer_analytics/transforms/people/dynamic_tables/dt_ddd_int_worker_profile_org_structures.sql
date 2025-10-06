-- dt_ddd_int_worker_profile_org_structures.sql

{%- set config_params = dynamic_table_config(
    schema_name='int_ddd_people',
    tags_list=['ddd_dynamic', 'worker_change_logs'],
    target_lag_value='downstream'
) -%}

{{ config(**config_params) }}

with changed_records as (
    select
        worker_profile_id,
        organization_id,
        source_system_timestamp as changed_at,
        org_structures
    from {{ ref('dt_ddd_int_worker_profile_changes') }}
    qualify row_number() over (
        partition by
            worker_profile_id,
            sha2(org_structures::string, 256)
        order by changed_at
    ) = 1
),

flattened_data as (
    select
        worker_profile_id,
        organization_id,
        changed_at,
        f.value['name']::string as org_structure_name,
        c.value['team']::string as position_team,
        f.index as structure_index,
        t.key as position_key,
        c.key as detail_key
    from changed_records,
        lateral flatten(input => org_structures) as f,
        lateral flatten(input => f.value) as t,
        lateral flatten(input => t.value) as c
    where org_structure_name is not null or position_team is not null
),

-- Add previous values with LAG
with_previous_values as (
    select
        worker_profile_id,
        organization_id,
        changed_at,
        org_structure_name,
        position_team,
        structure_index,
        position_key,
        detail_key,
        lag(org_structure_name) over (
            partition by worker_profile_id, structure_index, position_key, detail_key
            order by changed_at
        ) as prev_org_structure_name,
        lag(position_team) over (
            partition by worker_profile_id, structure_index, position_key, detail_key
            order by changed_at
        ) as prev_position_team
    from flattened_data
),

-- Track org_structure_name changes
org_name_changes as (
    select
        worker_profile_id,
        organization_id,
        'Employment Information' as category,
        'Organization Structure' as field_name,
        prev_org_structure_name as old_value,
        org_structure_name as new_value,
        changed_at
    from with_previous_values
    where
        (prev_org_structure_name is null and org_structure_name is not null)
        or (prev_org_structure_name is not null and org_structure_name is null)
        or (prev_org_structure_name != org_structure_name)
),

-- Track position_team changes
team_changes as (
    select
        worker_profile_id,
        organization_id,
        'Employment Information' as category,
        'Team' as field_name,
        prev_position_team as old_value,
        position_team as new_value,
        changed_at
    from with_previous_values
    where
        (prev_position_team is null and position_team is not null)
        or (prev_position_team is not null and position_team is null)
        or (prev_position_team != position_team)
)

-- Combine both change types
select * from org_name_changes
union all
select * from team_changes
