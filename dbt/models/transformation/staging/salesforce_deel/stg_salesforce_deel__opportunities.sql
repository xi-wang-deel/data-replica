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
        created_by_id as opportunity_created_by_id,
        synced_quote_id as quote_id,
        global_payroll_account_owner_c as global_payroll_account_owner_id,
        global_payroll_solution_engineer_user_c as global_payroll_solution_engineer_user_id,
        deel_hr_account_owner_c as opportunity_hr_solutions_consultant_id,
        peo_solutions_consultant_c as peo_solutions_consultant_id,
        mobility_solutions_consultant_c as opportunity_mobility_solutions_consultant_id,
        original_of_opp_id_c as original_order_form_opportunity_ids,
        related_associated_opportunity_c as related_associated_opportunity_id,
        renewal_opportunity_c as renewal_opportunity_id,
        record_type_id as opportunity_record_type_id,

        -- Strings
        billing_term_c as billing_term,
        deal_type_c as deal_type,
        name as opportunity_name,
        sdr_owner_c as sdr_owner_email,
        type as opportunity_type,
        stage_name,
        case
            when stage_name = 'Interest' then '0 - Interest'
            when stage_name = 'Pre-Qualification' then '1 - Pre-Qualification'
            when stage_name = 'Sales Qualified' then '2 - Sales Qualified'
            when stage_name = 'Evaluation' then '3 - Evaluation'
            when stage_name like '%Proposal%' then '4 - Proposal \ Negotiation'
            when stage_name = 'Mutual Agreement' then '5 - Mutual Agreement'
            when stage_name = 'Onboarding' then '6 - Onboarding'
            when stage_name = 'Closed Won' then '7 - Closed Won'
            when stage_name = 'Closed Lost' then '8- Closed Lost'
        end as stage_name_ordered,
        loss_reason_c as lost_reason,
        sub_loss_reason_c as lost_sub_reason,
        loss_detail_c as loss_detail,
        competitor_detail_c as competitor_detail,
        closed_lost_competitor_list_c as competitor,
        split_part(split_part(ai_notes_c, '*Close Lost Reason Category:* ', 2), '*', 1) as ai_notes_closed_lost_reason_category,
        split_part(split_part(ai_notes_c, '*Close Lost Summary:*', 2), '*', 1) as ai_notes_closed_lost_summary,
        split_part(split_part(ai_notes_c, '*Competitor:*', 2), '*', 1) as ai_notes_competitor,
        split_part(split_part(ai_notes_c, '*Pricing Specifics:* ', 2), '*', 1) as ai_notes_pricing_specifics,
        split_part(split_part(ai_notes_c, '*Prospects Pain Points:*', 2), '*', 1) as ai_notes_prospects_pain_points,
        split_part(split_part(ai_notes_c, '*Existing Systems:*', 2), '*', 1) as ai_notes_existing_systems,
        lead_source_category_v_2_c as opportunity_lead_source_category,
        lead_source_v_2_c as opportunity_lead_source,
        lead_source_asset_v_2_c as opportunity_lead_source_asset,
        lead_source_detail_v_2_c as opportunity_lead_source_detail,
        potential_to_close_c as forecasting_category,
        onboarding_journey_types_c as onboarding_journey_types,
        partner_lead_source_c as partner_lead_source,
        main_value_c as main_value,
        what_are_their_main_challenges_c as main_challenge,
        qualifying_source_type_c as qualifying_source_type,
        coalesce(
            nullif(qualifying_source_category_c, 'Other'),
            'no_qualifying_source_category_attributed'
        ) as qualifying_source_category,
        coalesce(
            nullif(horseman_c, 'Other'),
            'no_qualifying_horseman_attributed'
        ) as horseman,
        -- new fields stamped by Snowflake via outbound_salesforce_opportunity
        coalesce(
            qualifying_source_category_gtm_c, 'no_qualifying_source_category_attributed'
        ) as qualifying_source_category_gtm,
        coalesce(
            horseman_gtm_c, 'no_qualifying_horseman_attributed'
        ) as horseman_gtm,
        case
            when qualifying_source_category_c in ('Inbound Marketing Direct', 'Inbound Product', 'Direct Website Demo', 'In-App Demo', 'Self Sign Up')
                then 'Marketing'
            when qualifying_source_category_c in ('Outbound AE', 'AE Outbound')
                then 'AE'
            when
                qualifying_source_category_c in (
                    'Outbound SDR', 'Inbound Marketing Influenced', 'Inbound Marketing Influenced Demo',
                    'Inbound Partner Influenced', 'SDR Outbound', 'Marketing Influenced', 'Partner Influenced', 'CS Influenced'
                )
                then 'SDR'
            when qualifying_source_category in ('Inbound Partner', 'Partner Demo', 'Partner Referral')
                then 'Partner'
            when qualifying_source_category = 'CS Direct'
                then 'CS'
            else 'no_qualifying_horseman_attributed'
        end as qualifying_horseman,
        stage_of_opportunity_loss_c as loss_stage,
        missing_product_features_c as missing_product_features,
        missing_product_features_detail_c as missing_product_features_detail,
        upper(deal_room_status_c) as deal_room_status,
        sale_type_c as payspace_sale_type,
        superseding_quote_c as superseding_quote,
        discovery_sheet_c as discovery_sheet,
        m_etrics_c as metrics,
        economic_buyer_c as economic_buyer,
        decision_process_c as decision_process,
        decision_criteria_c as decision_criteria,
        pain_points_c as identify_pain,
        closed_won_competitor_list_c as competitor_list_closed_won,
        c_hampion_c as champion,
        details_champion_c as champion_details,
        next_step_c as next_step,
        discount_rationale_c as discount_rationale,
        closed_won_reason_c as closed_won_reason,
        other_reason_why_we_won_a_deal_c as closed_won_details,
        method_of_booking_c as method_of_booking,
        contract_type_c as benefit_referrals_contract_type,
        benefit_category_type_c as benefit_referrals_benefit_category_type,
        referral_country_c as benefit_referrals_referral_country,
        benefit_list_c as benefit_referrals_benefit_list,
        vendor_name_c as benefit_referrals_vendor_name,
        opportunity_progress_c as benefit_referrals_opportunity_progress,
        partnership_sub_type_c as partnership_sub_type,
        booking_status_at_sqo_c as booking_status_at_sqo,
        champion_c as winn_ai_champion,
        economic_buyer_1_c as winn_ai_economic_buyer,

        -- Booleans
        is_won,
        no_show_c as is_no_show,
        order_form_c as order_form,
        lp_opportunity_id_c is not null as is_from_legal_pad_migration,
        coalesce(billing_term_c rlike '.*Upfront$', false) as is_upfront_billing_term,
        iff(type in ('Sales Led Renewal', 'Auto-Renewal'), true, false) as is_renewal,
        iff(type = 'Sales Led Renewal', true, false) as is_sales_led_renewal,
        autorenew_c as has_auto_renewal,
        opted_out_of_auto_renewal_c as has_opted_out_of_auto_renewal,
        credit_roll_over_enabled_c as is_credit_rollover_enabled,
        client_want_open_market_or_ichra_c as benefit_referrals_client_want_open_market_or_ichra,
        client_want_to_transfer_existing_benefit_c as benefit_referrals_client_want_to_transfer_existing_benefit,
        did_client_request_benefit_referral_c as benefit_referrals_did_client_request_benefit_referral,

        -- Numeric
        expected_contractors_c as num_expected_ic,
        expected_ftes_c as num_expected_eor,
        expected_mrr_currency_c as expected_mrr,
        last_stage_change_in_days as num_days_since_last_stage_change,
        amount,
        loyalty_credits_c as loyalty_credits,
        partner_credits_c as partner_credits,
        credit_rollover_allowed_c / 100 as credit_rollover_percent_allowed,
        late_renewal_dd_exception_c as late_renewal_dd_exception_days,
        autorenew_days_c as auto_renewal_opt_out_days,
        eligible_ee_for_benefits_number_c as benefit_referrals_eligible_ee_for_benefits_number,
        eligible_employees_c as benefit_referrals_eligible_employees,
        datediff(month, start_date_c, end_date_c + interval '1 day') as order_form_duration_months,

        -- Dates
        created_date::date as opportunity_created_date,
        first_demo_date_c as first_demo_date,
        sales_qualified_date_c as sales_qualified_date,
        close_date as opportunity_close_date,
        signed_contract_date_c as order_form_signed_date,
        next_step_date_c as next_step_date,
        pre_qualification_date_c as pre_qualification_date,
        evaluation_date_c as evaluation_date,
        proposal_negotiation_date_c as proposal_negotiation_date,
        mutual_agreement_date_c as mutual_agreement_date,
        onboarding_date_c as onboarding_date,
        go_live_date_c as opportunity_go_live_date,
        start_date_c as order_form_start_date,
        end_date_c as order_form_end_date,
        auto_renewal_opt_out_date_n_c as previous_auto_renewal_opt_out_date,
        date_of_opt_out_c as opted_out_of_auto_renewal_date,

        -- Timestamps
        created_date as opportunity_created_at,
        medicc_last_updated_c as medicc_last_updated

    from {{ source('salesforce', 'opportunity') }}

    where
        not is_deleted
        and not _fivetran_deleted
        and lp_opportunity_id_c is null -- to remove the opps from LegalPad
)

select *
from final
