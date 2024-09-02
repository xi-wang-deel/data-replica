{{ config(
    schema = 'salesforce',
    tags= ['salesforce'],
    enabled = false
  ) }}

with account_data as (
    select
        account_id,
        account_name
    from {{ ref('active_salesforce_accounts') }}
)

select distinct
    opportunities.id as opportunity_id,
    opportunities.created_date as created_date,
    opportunities.owner_id as owner_id,
    opportunities.sdr_owner_user_c as sdr_owner,
    opportunities.account_id as account_id,
    opportunities.created_by_id,
    users.user_name as op_created_by_user_name,
    opportunities.contact_id,
    opportunities.name as opportunity_name,
    account_data.account_name as partner_account_name,
    opportunities.stage_name as stage_name,
    case
        when opportunities.stage_name = 'Interest'
            then '0 - Interest'
        when opportunities.stage_name = 'Pre-Qualification'
            then '1 - Pre-Qualification'
        when opportunities.stage_name = 'Sales Qualified'
            then '2 - Sales Qualified'
        when opportunities.stage_name = 'Evaluation'
            then '3 - Evaluation'
        when
            opportunities.stage_name in (
                'Proposal\Negotiation', 'Proposal \ Negotiation'
            ) then '4 - Proposal \ Negotiation'
        when opportunities.stage_name = 'Mutual Agreement'
            then '5 - Mutual Agreement'
        when opportunities.stage_name = 'Onboarding'
            then '6 - Onboarding'
        when opportunities.stage_name = 'Closed Won'
            then '7 - Closed Won'
        when opportunities.stage_name = 'Closed Lost'
            then '8- Closed Lost'
    end as stage_name_aggregated,
    opportunities.lead_source as lead_source,
    iff(
        opportunities.lead_source_detail_c is null,
        'not-set',
        opportunities.lead_source_detail_c
    ) as lead_source_details,
    opportunities.partner_lead_source_c as partner_ref_code,
    opportunities.first_demo_date_c as first_demo_date,
    opportunities.probability as probability, -- TO DISCUSS
    opportunities.sales_qualified_opportunity_c as is_sales_qualified,
    opportunities.sales_qualified_date_c::date as sales_qualified_date,
    opportunities.is_closed as is_closed,
    opportunities.close_date as close_date,
    opportunities.is_won as is_won,
    opportunities.type as type, -- TO DISCUSS // 70% null
    opportunities.fiscal as fiscal, -- TO DISCUSS
    opportunities.loss_reason_c as loss_reason,
    opportunities.sub_loss_reason_c as sub_loss_reason, -- TO DISCUSS
    opportunities.offered_platform_c as offered_platform, -- 52% null
    -- 95% null
    opportunities.closed_won_competitor_list_c as closed_won_competitor_list,
    --98% null
    opportunities.closed_lost_competitor_list_c as closed_lost_competitor_list,
    opportunities.eor_pricing_c as eor_pricing,
    opportunities.eor_partner_c as eor_partner,
    opportunities.expected_ftes_c as expected_ftes,
    opportunities.contractor_pricing_c as contractor_pricing,
    opportunities.expected_contractors_c as expected_contractors,
    opportunities.expected_shield_c as expected_shield, -- 99.96% null
    opportunities.ready_for_cs_onboarding_c as ready_for_onboarding,
    opportunities.onboarding_start_date_c as onboarding_start_date,
    opportunities.onboarding_completed_date_c as onboarding_completed_date,
    opportunities.client_first_payment_date_c as client_first_payment_date,
    opportunities.eors_first_pay_cycle_c as eors_first_pay_cycle,
    opportunities.ics_first_pay_cycle_c as ics_first_pay_cycle,
    coalesce(
        opportunities.shield_first_pay_cycle_c,
        opportunities.shield_first_pay_cycle_old_c
    ) as shield_first_pay_cycle,
    opportunities.main_pain_points_c,
    opportunities.main_value_c,
    opportunities.amount,
    opportunities.last_activity_date,
    opportunities.potential_to_close_c as potential_to_close,
    opportunities.partner_stack_lead_key_c as partner_stack_lead_key,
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
from
    {{ source('salesforce','opportunity') }} as opportunities
    left join {{ ref('sf_stage_processing_time') }} as period_stages
        on period_stages.opportunity_id = opportunities.id
    left join {{ ref('active_salesforce_users') }} as users
        on users.user_id = opportunities.created_by_id
    left join account_data
        on account_data.account_id = opportunities.partner_account_c
where
    opportunities.is_deleted = false
order by 1
