-- stg_deel_wiki__suggested_responses

{{
  config(
    materialized = 'view',
    schema = 'deel_wiki',
    tags = ['hourly']
  )
}}

with final as (

    select
        -- IDs
        id::varchar as suggested_response_id,
        conversation_content_id::varchar as conversation_content_id,

        -- Strings
        ai_response as suggested_ai_response,
        feedback,

        -- Booleans
        accepted_response as is_response_accepted,  -- only false currently

        -- Timestamps
        created_at::timestamp as created_at,
        updated_at::timestamp as updated_at

    from {{ source('wikijs_deel_stream', 'suggested_responses') }}
    where "_meta/op" != 'd'
    qualify row_number() over (partition by conversation_content_id order by updated_at desc) = 1  -- keep the latest row for each conversation_content_id

)

select *
from final
