{{
  config(
    schema = 'salesforce',
    tags = ['salesforce']
) }}

    select distinct
        o.id as opportunity_id,
        o.created_date as created_date,
        o.owner_id as owner_id,
        o.sdr_owner_user_c as sdr_owner,
        o.account_id as account_id,
        o.created_by_id,
        u.user_name as op_created_by_user_name,
        o.contact_id,
        o.name as opportunity_name,
        o.stage_name as stage_name,
        case
            when o.stage_name = 'Interest' then '0 - Interest'
            when o.stage_name = 'Pre-Qualification' then '1 - Pre-Qualification'
            when o.stage_name = 'Sales Qualified' then '2 - Sales Qualified'
            when o.stage_name = 'Evaluation' then '3 - Evaluation'
            when o.stage_name in ('Proposal\Negotiation', 'Proposal \ Negotiation') then '4 - Proposal \ Negotiation'
            when o.stage_name = 'Mutual Agreement' then '5 - Mutual Agreement'
            when o.stage_name = 'Onboarding' then '6 - Onboarding'
            when o.stage_name = 'Closed Won' then '7 - Closed Won'
            when o.stage_name = 'Closed Lost' then '8- Closed Lost'
        end as stage_name_aggregated,
        o.lead_source as lead_source,
        iff(o.lead_source_detail_c is null, 'not-set', o.lead_source_detail_c) as lead_source_details,
        o.partner_lead_source_c as partner_ref_code,
        o.first_demo_date_c as first_demo_date,
        o.probability as probability, -- TO DISCUSS
        o.sales_qualified_opportunity_c as is_sales_qualified,
        o.sales_qualified_date_c::date as sales_qualified_date,
        o.is_closed as is_closed,
        o.close_date as close_date,
        o.is_won as is_won,
        o.type as type, -- TO DISCUSS // 70% null
        o.fiscal as fiscal, -- TO DISCUSS
        o.loss_reason_c as loss_reason,
        o.sub_loss_reason_c as sub_loss_reason,-- TO DISCUSS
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
        coalesce(o.shield_first_pay_cycle_c, o.shield_first_pay_cycle_old_c) as shield_first_pay_cycle,
        o.main_pain_points_c,
        o.main_value_c,
        o.amount,
        o.last_activity_date,
        o.potential_to_close_c as potential_to_close,
        o.partner_stack_lead_key_c as partner_stack_lead_key,
        --days in each stage
        period_stages.days_in_prequalification,
        period_stages.days_in_salesqualified,
        period_stages.days_in_evaluation,
        period_stages.days_in_proposalnegotiation,
        period_stages.days_in_mutualagreement,
        period_stages.days_in_onboarding,
       --first date in each stage
        period_stages.first_prequalification_date,
        period_stages.first_salesqualified_date,
        period_stages.first_evaluation_date,
        period_stages.first_proposalnegotiation_date,
        period_stages.first_mutualagreement_date,
        period_stages.first_onboarding_date
    from {{ source('salesforce','opportunity') }} as o
    left join {{ ref('sf_stage_processing_time') }} as period_stages
        on period_stages.opportunity_id = o.id
    left join {{ ref('active_salesforce_users') }} as u
        on u.user_id = o.created_by_id
    where o.is_deleted = false
    order by 1
