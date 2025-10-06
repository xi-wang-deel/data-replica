-- stg_gong_data_cloud__conversation_participants.sql

{{ config(
    materialized = 'view',
    schema = 'gong_deel',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['conversation_key', 'email_address', 'name']) }} as unique_key,
        conversation_key,
        speaker_id,
        user_id,

        -- Strings
        email_address as participant_email,
        name as participant_name,
        type as participant_type,
        invitee_status,

        -- Timestamps
        etl_modified_datetime as updated_at

    from {{ source('gong_data_cloud', 'conversation_participants') }}
    where is_deleted = false
    qualify row_number() over (partition by conversation_key, participant_email, participant_name order by updated_at) = 1 -- needed to remove duplicated participants when people join twice perhaps on phone or by screen sharing etc. 
)

select *
from final
