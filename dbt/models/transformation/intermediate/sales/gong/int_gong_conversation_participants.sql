-- int_gong_conversation_participants
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['bi_daily']
) }}

with

participants as (
    select
        unique_key,
        conversation_key,
        speaker_id,
        user_id,
        lower(participant_email) as participant_email,
        participant_name,
        participant_type
    from {{ ref('stg_gong_data_cloud__conversation_participants') }}
),

salesforce_users as (
    select
        user_id,
        email,
        username
    from {{ ref('stg_salesforce_deel__users') }}
    -- filters to avoid duplicities
    where
        (sales_role is not null or cs_role is not null)
        and email not in ('evan@letsdeel.com', 'success@deel.com', 'grace@deel.com')
),

final as (
    select
        participants.*,
        sf_email.email as salesforce_email,
        sf_username.username as salesforce_username,
        coalesce(sf_email.user_id, sf_username.user_id) as salesforce_user_id
    from participants
        left join salesforce_users as sf_email
            on participants.participant_email = sf_email.email
        left join salesforce_users as sf_username
            on participants.participant_email = sf_username.username
)

select *
from final