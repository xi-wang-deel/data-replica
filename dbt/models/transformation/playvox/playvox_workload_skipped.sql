{{ config(
    materialized = "incremental",
    schema = "playvox",
    tags = ["playvox_api"],
    unique_key = "interaction_key",
    on_schema_change = "append_new_columns"
) }}

select distinct
    nullif(interaction_id, '')::bigint as interaction_id,
    nullif(workload_id, '') as workload_assignment_id,
    nullif(parent_user_id, '') as user_id,
    nullif(category_id, '') as category_id,
    nullif(reason, '') as reason,
    current_timestamp as db_updated_at,
    {{ dbt_utils.surrogate_key(['workload_assignment_id', 'interaction_id']) }} as interaction_key
from 
    {{ source('api', 'playvox_workload_skipped') }}