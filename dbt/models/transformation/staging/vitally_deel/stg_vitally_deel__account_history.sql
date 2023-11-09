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
            '20706f29-9893-487d-825f-f9a58d94ef6d', -- org: 23993
            'e4a78efa-cd42-47c8-baae-1078b2ddb214', -- org: 71863
            '6bd91712-b23b-4ee7-8322-42460fa0320a', -- org: 3536
            'f79b7c1c-e2d4-4122-8484-2ddb4b8f1d6a', -- org: 4674
            'c55edca3-3886-4b1a-9c08-f27a231156cf', -- org: 26737
            '89678564-c719-4834-b204-49e0e665765e', -- org: 74935
            '2640376c-2e27-497e-90ab-153d8e9d3acc', -- org: 50836
            '67bb79b3-2843-4d0a-81ce-ac6309b3752b', -- org: 10504
            'bcaab801-b2cb-4405-8eb5-27d29ad2ebcf', -- org: 82065
            'f37c5e5c-2633-4075-afb3-e3f71d782367', -- org: 17757
            '0d4c9ce5-ba48-455c-bb9f-9e85cf0fa040', -- org: 32655
            '0ee433b0-7605-4f3f-b3a2-73408c95b8f3', -- org: 5295
            '9ad55104-d5dc-4c25-9c01-c2e4cb509f00', -- org: 49006
            '10bcf189-fc6a-4cad-8508-3dbc8bf19c5c', -- org: 35425
            'ab40b58a-e6d4-49cc-97f8-9956fb52949a', -- org: 44427
            '0f67b958-14d6-4782-9dd2-2ba09c257ab4', -- org: 44205
            '62638278-e3d1-4611-a37e-c4ac4be3924a', -- org: 11846
            '3fbae403-05e8-4ec7-843e-bf0360872005', -- org: 49718
            'aa559f40-caf5-4642-a1f4-7ed559e318f4', -- org: 13036
            '374e9314-7fd7-475d-a5a7-60656dfa3ac4', -- org: 53080
            'b3dd99f2-5ee4-45da-9a41-fc7148455a80', -- org: 4247
            'ca2df484-3463-4d3c-a7cc-dd45d146d11b', -- org: 70941
            '38887731-ba21-4792-b5e0-f1da52d34bbd', -- org: 47755
            'f237716d-1ba8-42fa-8862-2a68da319928', -- org: 43047
            'bbf836c5-7963-455f-bd37-61af386baa96', -- org: 12763
            '07019902-827c-4fa8-83dd-d06a510fac28', -- org: 25257
            'a822593a-b042-475b-90e1-db60d2186884', -- org: 61869
            'd3e63add-7b48-4c20-9b17-0fc613a6b344', -- org: 48107
            '5b7ef13e-114a-4316-852b-dd0b76fda384', -- org: 38304
            'd83589c1-56c0-4ccd-99f4-24c3f85ebedd', -- org: 37185
            '2f4416a8-25a0-415f-9c9c-01623fd23913', -- org: 10782
            '8557b13f-78d6-4f7d-9795-6e8698624b28', -- org: 68558
            'e2f4f0c9-20e6-4dd5-bef6-428ae045ff24', -- org: 32454
            '523f4c44-cae5-42a2-917b-7c698d6f3453', -- org: 37780
            'a8ab4669-b9b6-4b36-9980-059e388fc09d', -- org: 47146
            '17358d11-cbb0-4817-9a8a-59079b36a4a4'  -- org: 37204
        )
)

select *
from final
