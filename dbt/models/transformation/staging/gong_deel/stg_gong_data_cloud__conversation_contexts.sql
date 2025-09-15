-- stg_gong_data_cloud__conversation_contexts.sql

{{ config(
    materialized = 'view',
    schema = 'gong_deel',
    tags = ['bi_daily']
) }}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['conversation_key', 'object_id']) }} as unique_key,
        conversation_key,
        object_id,
        mapped_fields_snapshot:name::string as salesforce_account_name,

        -- Strings
        object_type,

        -- Timestamps
        etl_modified_datetime as updated_at
    from {{ source('gong_data_cloud', 'conversation_contexts') }}
    where
        is_deleted = false
        and object_type != 'contact'
)

select *
from final
