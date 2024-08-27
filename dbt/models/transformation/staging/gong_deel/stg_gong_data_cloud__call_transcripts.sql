-- stg_gong_data_cloud__call_transcripts.sql

{{ config(
    materialized = 'table',
    schema = 'gong_deel',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        conversation_key,
        workspace_id,

        -- Timestamps
        etl_modified_datetime as updated_at,

        -- Unstructured
        transcript
    from {{ source('gong_data_cloud', 'call_transcripts') }}
    where
        is_deleted = false
)

select *
from final
