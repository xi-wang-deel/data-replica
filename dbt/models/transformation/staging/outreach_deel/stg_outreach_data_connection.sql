-- stg_outreach_data_connection
{{ config(
    materialized = 'table',
    schema = 'outreach_deel',
    tags = ['daily']
) }}

select
    {{ dbt_utils.generate_surrogate_key(['id', 'parent_id']) }} as unique_key,
    id as outreach_data_connection_id,
    parent_id as outreach_data_connection_parent_id,
    parent_type as outreach_data_connection_parent_type,
    type as outreach_data_connection_type
from {{ source('outreach', 'data_connection') }}
