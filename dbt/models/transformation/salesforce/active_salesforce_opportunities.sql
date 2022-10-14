{{ config({
    "schema": "salesforce",
    "tags": ["salesforce"]
    }
) }}

select
    o.id as opportunity_id,
    o.created_date as created_date,
    o.owner_id as owner_id,
    o.sdr_owner_user_c as sdr_owner,
    o.account_id as account_id,
    o.contact_id,
    o.name as opportunity_name,
    o.stage_name as stage_name, -- TO DISCUSS // ETL CHANGE
    o.lead_source as lead_source,
    o.partner_lead_source_c as partner_ref_code,
    o.first_demo_date_c as first_demo_date,
    o.probability as probability, -- TO DISCUSS
    o.sales_qualified_opportunity_c as is_sales_qualified,
    o.is_closed as is_closed,
    o.close_date as close_date,
    o.is_won as is_won,
    o.type as type, -- TO DISCUSS // 70% null
    o.fiscal as fiscal, -- TO DISCUSS
    o.loss_reason_c as loss_reason, -- TO DISCUSS
    o.offered_platform_c as offered_platform, -- 52% null
    o.closed_won_competitor_list_c as closed_won_competitor_list, -- 95% null
    o.closed_lost_competitor_list_c as closed_lost_competitor_list, --98% null

    o.eor_pricing_c as eor_pricing,
    o.eor_partner_c as eor_partner,
    o.expected_ftes_c as expected_ftes,
    o.contractor_pricing_c as contractor_pricing,
    o.expected_contractors_c as expected_contractors,
    o.expected_shield_c as expected_shield, -- 99.96% null

    o.ready_for_cs_onboarding_c as ready_for_onboarding,
    o.onboarding_start_date_c as onboarding_start_date,
    o.onboarding_completed_date_c as onboarding_completed_date,
    o.client_first_payment_date_c as client_first_payment_date,

    o.eors_first_pay_cycle_c as eors_first_pay_cycle,
    o.ics_first_pay_cycle_c as ics_first_pay_cycle,
    o.shield_first_pay_cycle_c as shield_first_pay_cycle,

    o.main_pain_points_c,
    o.main_value_c,
    case
        when h_stages.stage_name = 'Evaluation'
            then days_in_stage
        else null
    end as days_in_Evaluation,
    case
        when h_stages.stage_name = 'Interest'
            then days_in_stage
        else null
    end as days_in_Interest,
    case
        when h_stages.stage_name = 'Onboarding'
            then days_in_stage
        else null
    end as days_in_Onboarding,
    case
        when h_stages.stage_name = 'Mutual Agreement'
            then days_in_stage
        else null
    end as days_in_MutualAgreement,
    case
        when h_stages.stage_name = 'Pre-Qualification'
            then days_in_stage
        else null
    end as days_in_PreQualification,
    case
        when h_stages.stage_name = 'Sales Qualified'
            then days_in_stage
        else null
    end as days_in_SalesQualified,
        case
        when h_stages.stage_name = 'Unqualified'
            then days_in_stage
        else null
    end as days_in_Unqualified,
    case
        when h_stages.stage_name = 'Demo Set'
            then days_in_stage
        else null
    end as days_in_DemoSet,
        case
        when h_stages.stage_name = '1st Demo Follow up'
            then days_in_stage
        else null
    end as days_in_1stDemoFollowup,
    case
        when h_stages.stage_name = 'Interested'
            then days_in_stage
        else null
    end as days_in_Interested,
    case
        when h_stages.stage_name = 'Agreement'
            then days_in_stage
        else null
    end as days_in_Agreement,
    case
        when h_stages.stage_name = 'First Client to Deel'
            then days_in_stage
        else null
    end as days_in_FirstClienttoDeel,
    case
        when h_stages.stage_name in ('Proposal / Negotiation','Proposal/Negotiation')
            then days_in_stage
        else null
    end as days_in_ProposalNegotiation,
    case
        when h_stages.stage_name = 'Onboarding Scheduled'
            then days_in_stage
        else null
    end as days_in_OnboardingScheduled,
    case
        when h_stages.stage_name = 'Proposal'
            then days_in_stage
        else null
    end as days_in_Proposal,
    case
        when h_stages.stage_name = 'Onboarding Complete'
            then days_in_stage
        else null
    end as days_in_OnboardingComplete,
    case
        when h_stages.stage_name = 'Vendor of Choice'
            then days_in_stage
        else null
    end as days_in_VendorofChoice,
    case
        when h_stages.stage_name = 'Future'
            then days_in_stage
        else null
    end as days_in_Future,
    case
        when h_stages.stage_name = 'Closed'
            then days_in_stage
        else null
    end as days_in_Closed,
    case
        when h_stages.stage_name = 'Self-onboarding'
            then days_in_stage
        else null
    end as days_in_SelfOnboarding


from {{ source('salesforce','opportunity') }} o
left join {{ ref('active_salesforce_historic_stages') }} as h_stages
on h_stages.opportunity_id = o.id
order by 1