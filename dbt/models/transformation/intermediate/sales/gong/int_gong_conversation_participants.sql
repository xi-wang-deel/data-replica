-- int_gong_conversation_participants
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['hourly']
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
        username,
        name
    from {{ ref('stg_salesforce_deel__users') }}
    -- filters to avoid duplicities
    where
        (sales_role is not null or cs_role is not null)
        and email not in ('evan@letsdeel.com', 'success@deel.com', 'grace@deel.com')
    qualify (row_number() over (partition by name order by user_id)) = 1
),

final as (
    select
        p.*,
        coalesce(sf_email.email, sf_username.email, sf_name.email) as salesforce_email,
        coalesce(sf_email.username, sf_username.username, sf_name.username) as salesforce_username,
        coalesce(sf_email.user_id, sf_username.user_id, sf_name.user_id) as salesforce_user_id
    from participants as p
        left join salesforce_users as sf_email
            on p.participant_email = sf_email.email
        left join salesforce_users as sf_username
            on p.participant_email = sf_username.username
        left join salesforce_users as sf_name
            on p.participant_name = sf_name.name
    -- The same participant can join both as attendee & invitee so we just take the name once
    qualify row_number() over (
        partition by conversation_key,
            case when salesforce_user_id is not null then salesforce_user_id else unique_key end
        order by
            case
                when participant_type = 'attendee' then 1 -- Highest priority
                when participant_type = 'invitee' then 2
                else 3 -- Other roles
            end
    ) = 1
)

select *
from final
