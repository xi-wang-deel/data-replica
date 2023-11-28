{{ config(
    materialized = 'incremental',
    schema = 'vitally',
    tags = ['vitally', 'vitally_api'],
    unique_key = 'organization_key',
    full_refresh = false
) }}

select
    organization_id,
    current_date as partition_date,
    account_id,
    accountowner_id,
    csmid,
    accountexecutive_id,
    account_name,
    trialend_date,
    next_renewal_date,
    churned_at,
    first_seen_at,
    last_outbound_message_at,
    last_seen_at,
    last_inbound_message_at,
    mrr,
    nps_promoter_count,
    nps_passive_count,
    nps_detractor_count,
    user_count,
    healths_core,
    nps_score,
    key_roles,
    traits,
    segments,
    created_at,
    updated_at,
    dbt_updated_at,
    {{ dbt_utils.generate_surrogate_key(['organization_id', 'partition_date']) }} as organization_key
from {{ ref('vitally_api_accounts') }}
