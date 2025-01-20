-- rpt_benefit_referrals.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'salesforce',
    tags = ['salesforce']
) }}

with final as (
    select
        -- IDs
        opportunity_id,
        opportunity_main_poc_contact_id,

        -- Strings
        opportunity_name,
        stage_name,
        benefit_referrals_contract_type,
        benefit_referrals_benefit_category_type,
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
    where benefit_referrals_benefit_category_type is not null
)

select * from final
