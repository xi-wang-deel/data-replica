{{
  config(
    materialized = 'view',
    schema = 'dbt_vitally',
    tags = ['hourly'],
  )
}}

select
    -- IDs
    try_cast(organization_id as integer) as organization_id,
    account_id,
    accountowner_id as account_owner_id,
    csmid as csm_id,
    traits['SF_CSM_ID']::varchar as sf_csm_id,
    accountexecutive_id as account_executive_id,
    try_cast(traits['vitally.custom.mainUserPoc']::numeric as integer) as poc_profile_id,

    -- Strings
    account_name,
    traits['SF_CSM']::varchar as sf_csm_name,
    traits['SF_CSM_EMAIL']::varchar as sf_csm_email,
    traits['STATUS']::varchar as status,

    -- Numerics
    mrr,
    nps_promoter_count,
    nps_passive_count,
    nps_detractor_count,
    user_count,
    round(healths_core, 2) as health_score,
    nps_score,
    coalesce(traits['vitally.custom.obmEoRsFirstPayCycle'], 0)::numeric as eors_first_pay_cycle,
    coalesce(traits['vitally.custom.obmICsFirstPayCycle'], 0)::numeric as ics_first_pay_cycle,
    coalesce(traits['vitally.custom.obmShieldFirstPayCycle'], 0)::numeric as shield_first_pay_cycle,
    coalesce(traits['vitally.custom.hrisFirstPayCycle'], 0)::numeric as hris_first_pay_cycle,
    eors_first_pay_cycle + ics_first_pay_cycle + shield_first_pay_cycle + hris_first_pay_cycle as pts_target_active_contracts,

    -- Booleans
    last_outbound_message_at >= current_date() - interval '30 days' as is_contacted_in_last_30d,
    last_inbound_message_at >= current_date() - interval '30 days' as has_responded_in_last_30d,
    churned_at is not null as is_organization_churned_vitally,

    -- Dates
    trialend_date as trial_end_date,
    next_renewal_date,
    to_timestamp(traits['vitally.custom.targetFirstPaymentDate']::varchar)::date as pts_target_first_payment_date,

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
