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
        deel_salesforce_opportunity_id_c as deel_salesforce_opportunity_id,

        -- strings
        name,
        type,
        closed_lost_reason_c as closed_lost_reason,
        returning_customer_c as returning_customer,
        lead_source,
        stage_name,
        substage_ae_hold_c as substage_ae_hold,
        forecast_category,
        forecast_category_name,
        type_of_visas_c as type_of_visas,
        deel_opportunity_type_c as deel_opportunity_type,

        -- booleans
        is_won,
        is_closed,
        case
            when mr_entered_stage_date_booked_c is not null then true
            when mr_entered_stage_date_nurturing_c is not null then true
            when mr_entered_stage_date_qualified_c is not null then true
            when mr_entered_stage_date_agreement_sent_c is not null then true
            when mr_entered_stage_date_new_opportunity_c is not null then true
            when mr_entered_stage_date_introduced_to_ae_c is not null then true
            else false
        end as has_moved_through_stages,

        -- numerics
        amount,
        probability,

        -- dates
        close_date,
        fiscal,
        fiscal_year,
        fiscal_quarter,
        created_date,
        last_stage_change_date,
        mr_entered_stage_date_booked_c as mr_entered_stage_date_booked,
        mr_entered_stage_date_nurturing_c as mr_entered_stage_date_nurturing,
        mr_entered_stage_date_qualified_c as mr_entered_stage_date_qualified,
        mr_entered_stage_date_closed_won_c as mr_entered_stage_date_closed_won,
        mr_entered_stage_date_agreement_sent_c as mr_entered_stage_date_agreement_sent,
        mr_entered_stage_date_new_opportunity_c as mr_entered_stage_date_new_opportunity,
        mr_entered_stage_date_introduced_to_ae_c as mr_entered_stage_date_introduced_to_ae
    from {{ source('salesforce_legalpad', 'opportunity') }}
    where is_deleted = false
)

select *
from source
