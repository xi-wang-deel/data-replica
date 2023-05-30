-- stg_vitally_deel__account_history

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
        organization_key,
        organization_id,
        partition_date,
        account_id,
        accountowner_id as account_owner_id,
        csmid as csm_id,
    --     traits['SF_CSM_ID']::varchar as sf_csm_id,
        accountexecutive_id as account_executive_id,

        -- Strings
        account_name,
        traits['SF_CSM']::varchar as sf_csm_name,
        traits['SF_CSM_EMAIL']::varchar as sf_csm_email,
        nullif(trim(nullif(traits['vitally.custom.churnedReasonTest']::varchar, 'null')), '') as churned_reason,
        nullif(trim(nullif(traits['vitally.custom.churnSubreason']::varchar, 'null')), '') as churned_sub_reason,
        case
            when churned_reason = 'Disengaged Client' and churned_sub_reason = 'Undisclosed reason' then 'Non-Addressable' -- fixing CS labeling
            else traits['vitally.custom.churnSubreasonAddressable']::varchar
        end as churned_addressable,

        -- Numerics
        mrr,
        nps_promoter_count,
        nps_passive_count,
        nps_detractor_count,
        user_count,
        round(healths_core, 2) as health_score,
        nps_score,

        -- Booleans
        last_outbound_message_at >= current_date() - interval '30 days' as is_contacted_in_last_30d,
        last_inbound_message_at >= current_date() - interval '30 days' as has_responded_in_last_30d,

        -- Dates
        trialend_date as trial_end_date,
        next_renewal_date,
        nullif(traits['LAST_CHURN_MONTH']::varchar, 'NULL')::date as last_churn_month,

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
    from {{ ref('vitally_api_account_history') }}
)

select *
from final
