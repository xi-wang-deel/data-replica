-- stg_vitally_deel__accounts

{{
  config(
    materialized = 'view',
    schema = 'vitally_deel',
    tags = ['hourly'],
  )
}}

with final as (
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
        traits['sfdc.Onboarding_Manager_Account_Owner__r.Email']::varchar as obm_email,
        traits['sfdc.OBMManagerEmail_fx__c']::varchar as obm_manager_email,
        traits['vitally.custom.onboardingComplete']::varchar as onboarding_status,
        traits['STATUS']::varchar as status,
        traits['vitally.custom.handoffTier']::varchar as handoff_tier,
        traits['sfdc.CS_Customer_Tier__c']::varchar as cs_customer_tier,

        -- Numerics
        mrr,
        nps_promoter_count,
        nps_passive_count,
        nps_detractor_count,
        user_count,
        round(healths_core, 2) as health_score,
        nps_score,
        coalesce(traits['vitally.custom.obmEoRsFirstPayCycle']::numeric, 0) as eors_first_pay_cycle,
        coalesce(traits['vitally.custom.obmICsFirstPayCycle']::numeric, 0) as ics_first_pay_cycle,
        coalesce(traits['vitally.custom.obmShieldFirstPayCycle']::numeric, 0) as shield_first_pay_cycle,
        coalesce(traits['vitally.custom.hrisFirstPayCycle']::numeric, 0) as hris_first_pay_cycle,
        eors_first_pay_cycle + ics_first_pay_cycle + shield_first_pay_cycle + hris_first_pay_cycle as pts_target_active_contracts,
        traits['sfdc.Initial_MRR__c']::numeric as initial_mrr,

        -- Dates
        trialend_date as trial_end_date,
        next_renewal_date,
        to_timestamp(traits['vitally.custom.targetFirstPaymentDate']::varchar)::date as pts_target_first_payment_date,
        to_timestamp(traits['vitally.custom.obmDateAssigned']::varchar)::date as obm_assigned_date,
        to_timestamp(traits['vitally.custom.onboardingCompleteDate']::varchar)::date as onboarding_complete_date,
        to_timestamp(traits['vitally.custom.onboardingAbandonmentDate']::varchar)::date as onboarding_abandonment_date,

        -- Timestamps
        churned_at,
        first_seen_at,
        last_outbound_message_at,
        last_inbound_message_at,
        to_timestamp(traits['vitally.custom.lastCsmReceivedMessage']::varchar)::timestamp as last_csm_message_received_at,
        to_timestamp(traits['vitally.custom.testLastCsmSentMessage']::varchar)::timestamp as last_csm_message_sent_at,
        to_timestamp(traits['ONBOARDING_CHECK_LIST_COMPLETED_AT']::varchar)::timestamp as onboarding_check_list_completed_at,
        last_seen_at,
        created_at,
        updated_at,
        dbt_updated_at,

        -- Booleans
        last_outbound_message_at >= current_date() - interval '30 days' as is_contacted_in_last_30d,
        last_inbound_message_at >= current_date() - interval '30 days' as has_responded_in_last_30d,
        last_csm_message_sent_at >= current_date() - interval '30 days' as has_csm_sent_in_last_30d,
        last_csm_message_received_at >= current_date() - interval '30 days' as has_csm_received_in_last_30d,
        churned_at is not null as is_organization_churned_vitally,
        coalesce(traits['vitally.custom.onboardingAbandonment']::boolean, false) as is_onboarding_abandoned,
        coalesce(traits['vitally.custom.onboardingAbandonmentAddressable']::boolean, false) as is_onboarding_abandonment_addressable,
        dayofweek(current_date) not in (0, 7) as is_current_date_weekday,

        -- JSON
        key_roles,
        traits,
        segments
    from {{ ref('vitally_api_accounts') }}
    where
        organization_id is not null
        and account_id not in ( -- removing ignored/deleted accounts
            '56b7fdbe-01d3-4edd-a939-d44ccb2938f2', -- org: 84539
            'bcaab801-b2cb-4405-8eb5-27d29ad2ebcf', -- org: 82065
            '6939e277-dae8-4eae-8146-13e47e6da103', -- org: 81855
            '89678564-c719-4834-b204-49e0e665765e', -- org: 74935
            '01e28171-58b9-45f6-80c2-0bd866d19f15', -- org: 57214
            '10bcf189-fc6a-4cad-8508-3dbc8bf19c5c', -- org: 35425
            '0d4c9ce5-ba48-455c-bb9f-9e85cf0fa040', -- org: 32655
            'a9fc6514-2f8c-4a5e-85b1-61254e0bef81', -- org: 8403
            '5536b00b-ed67-4af7-b1bb-6c70254c64ab', -- org: 5489
            '5586c1a1-bd78-427f-8314-fbdc5a5922eb', -- org: 5489
            '20706f29-9893-487d-825f-f9a58d94ef6d' -- org: 23993
        )
)

select *
from final
