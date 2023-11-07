-- stg_salesforce_deel__opportunities.sql

{{ config(
    materialized = 'view',
    schema = 'salesforce_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        -- IDs
        id as opportunity_id,
        owner_id as opportunity_owner_id,
        account_id,
        contact_id as opportunity_main_contact_id,
        sdr_owner_user_c as opportunity_sdr_owner_id,
        main_poc_c as opportunity_main_poc_contact_id,

        -- Strings
        name as opportunity_name,
        sdr_owner_c as sdr_owner_email,
        type as opportunity_type,
        stage_name,
        case
            when stage_name = 'Interest' then '0 - Interest'
            when stage_name = 'Pre-Qualification' then '1 - Pre-Qualification'
            when stage_name = 'Sales Qualified' then '2 - Sales Qualified'
            when stage_name = 'Evaluation' then '3 - Evaluation'
            when stage_name in ('Proposal\Negotiation', 'Proposal \ Negotiation') then '4 - Proposal \ Negotiation'
            when stage_name = 'Mutual Agreement' then '5 - Mutual Agreement'
            when stage_name = 'Onboarding' then '6 - Onboarding'
            when stage_name = 'Closed Won' then '7 - Closed Won'
            when stage_name = 'Closed Lost' then '8- Closed Lost'
        end as stage_name_ordered,
        loss_reason_c as lost_reason,
        sub_loss_reason_c as lost_sub_reason,
        loss_detail_c as loss_detail,
        competitor_detail_c as competitor_detail,
        lead_source as opportunity_lead_source,
        potential_to_close_c as forecasting_category,
        onboarding_journey_types_c as onboarding_journey_types,
        partner_lead_source_c as partner_lead_source,

        -- Booleans
        is_won,

        -- Numeric
        expected_contractors_c as num_expected_ic,
        expected_ftes_c as num_expected_eor,
        amount as expected_mrr,
        iff(how_do_they_hire_manage_employees_c is not null, 1, 0) as how_do_they_hire_manage_employees_populated,
        iff(what_are_their_main_challenges_c is not null, 1, 0) as what_are_their_main_challenges_populated,
        iff(what_is_the_prospects_timeline_c is not null, 1, 0) as what_is_the_prospects_timeline_populated,
        iff(pre_qualification_notes_populated_c, 1, 0) as pre_qualification_notes_populated,
        iff(first_demo_date_c is not null, 1, 0) as first_demo_date_populated,

        -- Timestamps
        created_date as opportunity_created_at,
        first_demo_date_c as first_demo_date,
        sales_qualified_date_c as sales_qualified_date,
        close_date as opportunity_close_date

    from -- raw.salesforce.opportunity
        {{ source('salesforce', 'opportunity') }}

    where
        not is_deleted
        and not _fivetran_deleted
)

select *
from final
