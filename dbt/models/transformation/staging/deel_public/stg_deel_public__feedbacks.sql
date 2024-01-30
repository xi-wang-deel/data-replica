-- stg_deel_public__feedbacks.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'feedback_id',
    tags = ['hourly']
  )
}}


with final as (
    select
        -- IDs
        id as feedback_id,
        profileid as profile_id,
        contract_id,

        -- Strings
        topic,
        text,
        user_type,
        country,
        categoryid as category_type,

        -- Timestamps
        createdat as created_at,
        deletedat as deleted_at,
        updatedat as updated_at,
        _fivetran_synced

    from {{ source('deel_public', 'feedbacks') }}
    where
        _fivetran_deleted = false
)

select *
from final
