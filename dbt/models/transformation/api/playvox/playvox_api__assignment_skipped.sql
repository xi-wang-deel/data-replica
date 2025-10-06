{{ config(
    materialized = 'incremental',
    transient = false,
    schema = 'playvox',
    tags = ['playvox'],
    unique_key = 'interaction_key',
    on_schema_change = 'append_new_columns'
) }}

select distinct
    nullif(interaction_id, '')::bigint as interaction_id,
    nullif(assignment_id, '') as workload_assignment_id,
    nullif(parent_user_id, '') as user_id,
    nullif(category_id, '') as category_id,
    nullif(reason, '') as reason,
    current_timestamp as db_updated_at,
    platform_type as platform,
    {{ dbt_utils.generate_surrogate_key(['workload_assignment_id', 'interaction_id', 'platform', 'reason']) }} as interaction_key
from
    {{ source('api', 'playvox_assignments_skipped') }}
