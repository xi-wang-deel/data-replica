-- vitally_accounts_api.sql

{{
  config(
    materialized = 'table',
    schema = 'success',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'account_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        organization_id,
        account_id,
        account_owner_id,
        csm_id,
        sf_csm_id,
        account_executive_id,
        poc_profile_id,

        -- Strings
        account_name,
        sf_csm_name,
        sf_csm_email,
        obm_email,
        obm_manager_email,
        onboarding_status,
        status,
        handoff_tier,
        cs_customer_tier,

        -- Numerics
        mrr,
        nps_promoter_count,
        nps_passive_count,
        nps_detractor_count,
        user_count,
        health_score,
        nps_score,
        eors_first_pay_cycle,
        ics_first_pay_cycle,
        shield_first_pay_cycle,
        hris_first_pay_cycle,
        pts_target_active_contracts,
        initial_mrr,

        -- Booleans
        is_contacted_in_last_30d,
        has_responded_in_last_30d,
        has_csm_sent_in_last_30d,
        has_csm_received_in_last_30d,
        is_organization_churned_vitally,
        is_onboarding_abandoned,
        is_onboarding_abandonment_addressable,

        -- Dates
        trial_end_date,
        next_renewal_date,
        pts_target_first_payment_date,
        obm_assigned_date,
        onboarding_complete_date,
        onboarding_abandonment_date,

        -- Timestamps
        churned_at,
        first_seen_at,
        last_outbound_message_at,
        last_inbound_message_at,
        last_csm_message_received_at,
        last_csm_message_sent_at,
        onboarding_check_list_completed_at,
        last_seen_at,
        created_at

    from {{ ref('stg_vitally_deel__accounts') }}
)

select *
from final
