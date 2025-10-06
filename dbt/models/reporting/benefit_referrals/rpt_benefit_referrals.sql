-- rpt_benefit_referrals.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'salesforce',
    tags = ['bi_daily']
) }}

with final as (
    select
        -- IDs
        account_id,
        opportunity_id,
        opportunity_main_poc_contact_id,

        -- Strings
        opportunity_name,
        stage_name,
        benefit_referrals_contract_type,
        benefit_referrals_benefit_category_type,
        case
            when opportunity_record_type_id = '012Vw000000IAddIAG' then 'Benefits Referrals'
            when opportunity_record_type_id = '012Vw000000wJv7IAE' then 'PEO Benefit'
        end as benefit_type,
        benefit_referrals_referral_country,
        benefit_referrals_benefit_list,
        benefit_referrals_vendor_name,
        benefit_referrals_opportunity_progress,

        -- Booleans
        benefit_referrals_client_want_open_market_or_ichra,
        benefit_referrals_client_want_to_transfer_existing_benefit,
        benefit_referrals_did_client_request_benefit_referral,

        -- Numeric
        amount,
        benefit_referrals_eligible_ee_for_benefits_number,
        benefit_referrals_eligible_employees,

        -- Timestamps
        opportunity_created_at,
        opportunity_close_date
    from {{ ref('stg_salesforce_deel__opportunities') }}
    where opportunity_record_type_id in ('012Vw000000IAddIAG', '012Vw000000wJv7IAE')
)

select * from final
