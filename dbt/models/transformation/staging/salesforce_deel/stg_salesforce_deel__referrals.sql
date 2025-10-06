-- stg_salesforce_deel__referrals.sql

{{ config(
    materialized = 'view',
    schema = 'salesforce_deel',
    tags = ['salesforce']
  )
}}


with final as (
    select
        -- IDs
        id as referral_id,
        opportunity_c as opportunity_id,
        account_c as account_id,
        owner_id,
        csm_owner_c as csm_id,
        record_type_id,

        -- Strings
        name as referral_name,
        referral_type_c as referral_type,
        stage_c as referral_stage,
        products_of_interest_c as products_of_interest,
        signals_c as pql_signal_list,
        details_c as details,
        status_c as status,
        call_result_c as call_result,
        reason_c as reason,

        -- Timestamps
        created_date as referral_created_at
    from {{ source('salesforce', 'referral_c') }}
    where is_deleted = false
)

select * from final
