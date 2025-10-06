{{ config(
    materialized = 'incremental',
    transient = false,
    schema = 'playvox',
    tags = ['playvox'],
    unique_key = 'interaction_key',
    on_schema_change = 'append_new_columns'
) }}

select distinct
    _id::bigint as interaction_id,
    nullif(assignment_id, '') as workload_assignment_id,
    nullif(parent_user_id, '') as user_id,
    nullif(user_id, '') as interaction_user_id,
    nullif(evaluation_id, '') as evaluation_id,
    nullif(reassigned_from, '') as reassigned_from,
    nullif(completed, '')::boolean as completed,
    current_timestamp as db_updated_at,
    platform_type as platform,
    {{ dbt_utils.generate_surrogate_key(['workload_assignment_id', 'interaction_id', 'platform']) }} as interaction_key
from
    {{ source('api', 'playvox_assignments_interactions') }}
