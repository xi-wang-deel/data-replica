--stg_salesforce_legalpad__opportunity.sql

{{
  config(
    materialized = 'view',
    schema = 'salesforce_legalpad',
    tags = ['legalpad']
  )
}}

with source as (
    select
        -- ids
        id as opportunity_id,
        owner_id,
        account_executive_c,
        account_id,
        contact_id,
        beneficiary_c,
        referred_by_c,
        referred_by_account_c,
        sdr_c,
        campaign_id,
        contract_id,
        record_type_id,

        -- strings
        name,
        type,
        closed_lost_reason_c,
        returning_customer_c,
        lead_source,
        stage_name,
        substage_ae_hold_c,
        forecast_category,
        forecast_category_name,
        type_of_visas_c,

        -- booleans
        is_won,
        is_closed,

        -- numerics
        amount,
        probability,

        -- dates
        close_date,
        fiscal,
        fiscal_year,
        fiscal_quarter,
        created_date,
        mr_entered_stage_date_booked_c,
        mr_entered_stage_date_nurturing_c,
        mr_entered_stage_date_qualified_c,
        mr_entered_stage_date_closed_won_c,
        mr_entered_stage_date_agreement_sent_c,
        mr_entered_stage_date_new_opportunity_c,
        mr_entered_stage_date_introduced_to_ae_c
    from {{ source('salesforce_legalpad', 'opportunity') }}
    where is_deleted = false
    )

    select *
    from source
