{{
  config(
    materialized = 'incremental',
    transient = false,
    schema = 'api_vitally',
    tags = ['vitally_users_api'],
    unique_key = 'vitally_user_id',
    on_schema_change = 'append_new_columns',
    full_refresh = false,
    enabled = false
  )
}}

select
    nullif(id, '') as vitally_user_id,
    nullif(externalid, '') as profile_id,
    nullif(name, '') as name,
    nullif(email, '') as email,
    nullif(avatar, '') as avatar,
    nullif(joindate, '')::timestamptz as joined_at,
    nullif(lastseentimestamp, '')::timestamptz as last_seen_at,
    nullif(deactivatedat, '')::timestamptz as deactivated_at,
    nullif(firstknown, '')::timestamptz as firstk_nown,
    nullif(lastinboundmessagetimestamp, '')::timestamptz as last_inbound_message_at,
    nullif(lastoutboundmessagetimestamp, '')::timestamptz as last_outbound_message_at,
    nullif(npslastfeedback, '') as nps_last_feedback,
    nullif(npslastrespondedat, '')::timestamptz as nps_last_responded_at,
    nullif(npslastscore, '')::numeric(12, 2) as nps_last_score,
    nullif(unsubscribedfromconversations, '')::boolean as is_unsubscribed_from_conversations,
    parse_json(replace(nullif(segments, ''), 'None', 'null')) as segments,
    parse_json(replace(nullif(accounts, ''), 'None', 'null')) as accounts,
    parse_json(replace(nullif(traits, ''), 'None', 'null')) as traits,
    nullif(createdat, '')::timestamptz as created_at,
    nullif(updatedat, '')::timestamptz as updated_at
from {{ source('api', 'vitally_api_users') }}
where
    updated_at = (select max(updatedat::timestamptz) from {{ source('api', 'vitally_api_users') }} where id = id)
qualify row_number() over (partition by vitally_user_id order by updated_at) = 1
