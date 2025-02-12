{{
  config(
    materialized = 'incremental',
    transient = false,
    schema = 'api_vitally',
    tags = ['vitally_api'],
    unique_key = 'account_id',
    on_schema_change = 'append_new_columns',
    full_refresh = false,
    enabled = false
  )
}}


select
    case
        when externalid ilike '%-%' then null
        else
            nullif(externalid, ''
            )
    end as organization_id,
    nullif(id, '') as account_id,
    nullif(accountownerid, '') as accountowner_id,
    nullif(csmid, '') as csmid,
    nullif(accountexecutiveid, '') as accountexecutive_id,
    nullif(name, '') as account_name,

    nullif(trialenddate, '')::date as trialend_date,
    nullif(nextrenewaldate, '')::date as next_renewal_date,
    nullif(churnedat, '')::timestamp_tz as churned_at,
    nullif(firstseentimestamp, '')::timestamp_tz as first_seen_at,
    nullif(lastoutboundmessagetimestamp, '')::timestamp_tz as last_outbound_message_at,
    nullif(lastseentimestamp, '')::timestamp_tz as last_seen_at,
    nullif(lastinboundmessagetimestamp, '')::timestamp_tz as last_inbound_message_at,

    nullif(mrr, '')::numeric(32, 2) as mrr,
    nullif(npspromotercount, '')::int as nps_promoter_count,
    nullif(npspassivecount, '')::int as nps_passive_count,
    nullif(npsdetractorcount, '')::int as nps_detractor_count,
    nullif(userscount, '')::int as user_count,
    nullif(healthscore, '')::numeric(5, 3) as healths_core,
    nullif(npsscore, '')::numeric(6, 3) as nps_score,

    parse_json(replace(nullif(keyroles, ''), 'None', 'null')) as key_roles,
    parse_json(replace(nullif(traits, ''), 'None', 'null')) as traits,
    parse_json(replace(nullif(segments, ''), 'None', 'null')) as segments,

    nullif(createdat, '')::timestamp_tz as created_at,
    nullif(updatedat, '')::timestamp_tz as updated_at,
    current_timestamp as dbt_updated_at
from {{ source('api', 'vitally_api_accounts') }}
