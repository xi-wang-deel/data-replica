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
        createdat::timestamp_tz as created_at,
        deletedat::timestamp_tz as deleted_at,
        updatedat::timestamp_tz as updated_at,
        flow_published_at::timestamp_tz as _fivetran_synced

    from {{ source('deel_public_stream', 'feedbacks') }}
    where
        "_meta/op" != 'd'
)

select *
from final
