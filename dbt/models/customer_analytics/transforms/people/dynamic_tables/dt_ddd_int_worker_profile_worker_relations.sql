-- dt_ddd_int_worker_profile_worker_relations.sql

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
        worker_relations
    from {{ ref('dt_ddd_int_worker_profile_changes') }}
    qualify row_number() over (
        partition by
            worker_profile_id,
            sha2(worker_relations::string, 256)
        order by changed_at
    ) = 1
),

flattened_data as (
    select
        worker_profile_id,
        organization_id,
        changed_at,
        f.value['relation']::string as worker_relation_type,
        f.value['displayname']::string as worker_relation_person,
        f.index as relation_index
    from changed_records,
        lateral flatten(input => worker_relations) as f
    where worker_relation_type is not null or worker_relation_person is not null
),

-- Add previous values with LAG
with_previous_values as (
    select
        worker_profile_id,
        organization_id,
        changed_at,
        worker_relation_type,
        worker_relation_person,
        relation_index,
        lag(worker_relation_type) over (
            partition by worker_profile_id, relation_index
            order by changed_at
        ) as prev_worker_relation_type,
        lag(worker_relation_person) over (
            partition by worker_profile_id, relation_index
            order by changed_at
        ) as prev_worker_relation_person
    from flattened_data
),

-- Track relation type changes
relation_type_changes as (
    select
        worker_profile_id,
        organization_id,
        'Worker Relations' as category,
        'Relation Type' as field_name,
        prev_worker_relation_type as old_value,
        worker_relation_type as new_value,
        changed_at
    from with_previous_values
    where
        (prev_worker_relation_type is null and worker_relation_type is not null)
        or (prev_worker_relation_type is not null and worker_relation_type is null)
        or (prev_worker_relation_type != worker_relation_type)
),

-- Track relation person changes
relation_person_changes as (
    select
        worker_profile_id,
        organization_id,
        'Worker Relations' as category,
        'Related Person' as field_name,
        prev_worker_relation_person as old_value,
        worker_relation_person as new_value,
        changed_at
    from with_previous_values
    where
        (prev_worker_relation_person is null and worker_relation_person is not null)
        or (prev_worker_relation_person is not null and worker_relation_person is null)
        or (prev_worker_relation_person != worker_relation_person)
)

-- Combine both change types
select * from relation_type_changes
union all
select * from relation_person_changes
