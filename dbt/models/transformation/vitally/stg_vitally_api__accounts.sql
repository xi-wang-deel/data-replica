{{
  config(
    materialized = 'view',
    schema = 'dbt_vitally',
    tags = ['vitally', 'vitally_api'],
  )
}}

select
    -- IDs
    organization_id,
    account_id,
    accountowner_id as account_owner_id,
    csmid as csm_id,
    accountexecutive_id as account_executive_id,

    -- Strings
    account_name,

    -- Numerics
    mrr,
    nps_promoter_count,
    nps_passive_count,
    nps_detractor_count,
    user_count,
    healths_core as health_score,
    nps_score,

    -- Booleans

    -- Dates
    trialend_date as trial_end_date,
    next_renewal_date,

    -- Timestamps
    churned_at,
    first_seen_at,
    last_outbound_message_at,
    last_seen_at,
    last_inbound_message_at,
    created_at,
    updated_at,
    dbt_updated_at,

    -- JSON
    key_roles,
    traits,
    segments
from {{ ref('vitally_api_accounts') }}
