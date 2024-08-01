{{
  config(
    materialized = 'incremental',
    transient = false,
    schema = 'api_vitally',
    tags = ['vitally_users_api'],
    unique_key = 'vitally_user_id',
    on_schema_change = 'append_new_columns',
    full_refresh = false
  )
}}

select
    nullif(u.id, '') as vitally_user_id,
    nullif(u.externalid, '') as profile_id,
    nullif(u.name, '') as name,
    nullif(u.email, '') as email,
    nullif(u.avatar, '') as avatar,
    nullif(u.joindate, '')::timestamptz as joined_at,
    nullif(u.lastseentimestamp, '')::timestamptz as last_seen_at,
    nullif(u.deactivatedat, '')::timestamptz as deactivated_at,
    nullif(u.firstknown, '')::timestamptz as firstk_nown,
    nullif(u.lastinboundmessagetimestamp, '')::timestamptz as last_inbound_message_at,
    nullif(u.lastoutboundmessagetimestamp, '')::timestamptz as last_outbound_message_at,
    nullif(u.npslastfeedback, '') as nps_last_feedback,
    nullif(u.npslastrespondedat, '')::timestamptz as nps_last_responded_at,
    nullif(u.npslastscore, '')::numeric(12,2) as nps_last_score,
    nullif(u.unsubscribedfromconversations, '')::boolean as is_unsubscribed_from_conversations,
    parse_json(replace(nullif(u.segments, ''), 'None', 'null')) as segments,
    parse_json(replace(nullif(u.accounts, ''), 'None', 'null')) as accounts,
    parse_json(replace(nullif(u.traits, ''), 'None', 'null')) as traits,
    nullif(u.createdat, '')::timestamptz as created_at,
    nullif(u.updatedat, '')::timestamptz as updated_at
from {{ source('api', 'vitally_api_users') }} u
where
    updated_at = (select max(updatedat::timestamptz) from {{ source('api', 'vitally_api_users') }} where id = u.id)
qualify row_number() over (partition by vitally_user_id order by updated_at) = 1