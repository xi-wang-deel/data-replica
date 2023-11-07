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

        -- Churn Reasons & Subreasons
        nullif(trim(nullif(traits['vitally.custom.churnedReasonTest']::varchar, 'null')), '') as churned_reason_parsed,
        nullif(trim(nullif(traits['vitally.custom.churnSubreason']::varchar, 'null')), '') as churned_sub_reason_parsed,
        case -- add case statement to fix CS labeling - DR-9850
            when
                churned_reason_parsed = 'EOR Problems'
                and churned_sub_reason_parsed in ('Poor Employee Experience', 'Contract issues', 'Poor Termination Experience')
                then 'EOR Experience'
            when
                churned_reason_parsed = 'Withdrawal Problems' and churned_sub_reason_parsed = 'Contractor withdrawal issues'
                then 'Contractor & Payment Experience'
            when churned_reason_parsed = 'Poor CX' and churned_sub_reason_parsed = 'No resolutions' then 'Client Experience'
            when churned_reason_parsed = 'Product Adoption' and churned_sub_reason_parsed = 'Product too complex' then 'Client Experience'
            else churned_reason_parsed
        end as churned_reason,
        case -- add case statement to fix CS labeling - DR-9850
            when
                churned_reason_parsed = 'No Churn Risk' and churned_sub_reason_parsed = 'No Churn Risk'
                then 'No Churn Risk (Utilizing PAYG Contracts)'
            when
                churned_reason_parsed = 'Withdrawal Problems' and churned_sub_reason_parsed = 'Contractor withdrawal issues'
                then 'Contractor Withdrawal Issues'
            when
                churned_reason_parsed = 'EOR Problems' and churned_sub_reason_parsed = 'Poor Termination Experience'
                then 'Poor Offboarding Experience'
            when churned_reason_parsed = 'Poor CX' and churned_sub_reason_parsed = 'No resolutions' then 'Poor Customer Support'
            when churned_reason_parsed = 'Product Adoption' and churned_sub_reason_parsed = 'Product too complex' then 'Poor Product Adoption'
            else churned_sub_reason_parsed
        end as churned_sub_reason,
        case -- add case statement to fix CS labeling
            when churned_reason = 'Disengaged Client' and churned_sub_reason = 'Undisclosed reason' then 'Non-Addressable'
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
