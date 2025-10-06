-- stg_salesforce_deel__accounts

{{ config(
    materialized = 'view',
    schema = 'salesforce_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        -- IDs
        id as account_id,
        case
            when
                try_to_numeric(deel_company_id_c) is not null
                and try_to_numeric(deel_company_id_c)::varchar = deel_company_id_c
                and id != '0016Q00001WI6zMQAT' -- hotfix for dupe org ID, to remove ASAP
                then deel_company_id_c
        end as organization_id,
        owner_id as account_owner_id,
        sdr_owner_user_c as sdr_owner_id,
        onboarding_manager_account_owner_c as account_onboarding_manager_id,
        alliance_manager_c as account_alliance_manager_id,
        record_type_id,
        partner_account_c as partner_account_id,
        alliance_account_source_c as alliance_source_account_id,
        user_c as csm_id,
        main_poc_c as account_main_poc_contact_id,
        bdr_account_owner_c as bdr_account_owner_id,
        peo_obm_c as peo_obm_id,
        parent_id as parent_account_id,
        hofy_organization_id_c as hofy_organization_id,
        deel_it_sdr_account_owner_c as deel_it_sdr_account_owner_id,
        deel_it_solutions_consultant_c as deel_it_solutions_consultant_id,
        mobility_sdr_account_owner_c as mobility_sdr_account_owner_id,
        mobility_solutions_consultant_c as account_mobility_solutions_consultant_id,
        hris_solutions_consultant_c as hris_solutions_consultant_id,

        -- Strings
        name as account_name,
        lower(website) as account_website,
        cs_customer_tier_c as cs_customer_tier,
        country_iso_code_c as account_country_iso_code,
        billing_country as account_billing_country_name,
        company_hq_c as account_company_hq_country_name,
        type as account_type,
        partner_channel_c_c as partner_channel,
        partner_type_c_c as partner_type,
        partner_priority_c as partner_priority,
        lower(partner_lead_source_c) as partner_ref_code,
        team_size_segment_c as account_company_size,
        case
            when team_size_segment_c in ('1-50', '51-200') then 'SMB'
            when team_size_segment_c = '201-2000' then 'MM'
            when team_size_segment_c = '2000+' then 'ENT'
        end as account_company_size_segment,
        client_segment_c as account_csm_segment,
        industry as account_industry,
        owned_entities_c as owned_entities,
        account_source,
        main_poc_territory_c as main_poc_territory,
        rev_ops_territory_name_c as revops_account_territory,
        ae_territory_designation_c as ae_territory_designation,
        sdr_territory_designation_c as sdr_territory_designation,
        vitally_onboarding_status_c as vitally_onboarding_status,
        vitally_target_first_payment_date_c as vitally_target_first_payment_date,
        stage_c as account_stage,
        bda_account_status_c as bda_account_status,
        account_status_c as account_status,
        frontier_score_c as frontier_score,
        crunchbase_crunchbase_url_c as crunchbase_url,
        crunchbase_crunchbase_categories_c as crunchbase_categories,
        crunchbase_acquired_by_c as crunchbase_acquired_by,
        crunchbase_country_c as crunchbase_country,
        crunchbase_latest_round_funding_type_series_c as crunchbase_latest_round_funding_type_series,
        crunchbase_all_investors_c as crunchbase_all_investors,
        current_accounting_software_c as current_accounting_software,
        current_hris_c as current_hris,
        current_contractor_eor_provider_c as current_contractor_eor_provider,
        current_domestic_payroll_c as current_domestic_payroll_provider,
        partner_lead_source_c as partner_lead_source,
        partner_sub_channel_c as partner_sub_channel,
        partner_commercial_model_c as partner_commercial_model,
        account_domain_c as account_domain,
        potential_ics_discovery_notes_c as potential_ics_discovery_notes,
        segment_rev_ops_c as segment_rev_ops,
        linked_in_company_size_c as linkedin_company_size,
        linked_in_url_c as linkedin_url,
        partner_tier_c as partner_tier,
        expected_csm_client_segment_c as expected_csm_client_segment,
        account_tags_c as account_tags,
        accelerator_c as accelerator,

        -- Numerics
        initial_mrr_c as account_initial_mrr,
        1.0 * pre_qualification_completion_score_c / 5 as pre_qualification_completion_score,
        crunchbase_crunchbase_rank_c as crunchbase_rank,
        crunchbase_latest_round_money_raised_in_usd_c as crunchbase_latest_round_money_raised_in_usd,
        crunchbase_number_of_acquisitions_c as crunchbase_number_of_acquisitions,
        partner_offer_amount_c as partner_offer_amount,
        enr_employee_count_c as total_workforce,
        enr_nam_employee_count_c as total_workforce_nam,
        enr_latam_employee_count_c as total_workforce_latam,
        enr_emea_employee_count_c as total_workforce_emea,
        enr_apac_employee_count_c as total_workforce_apac,
        crediting_window_exception_integer_c as crediting_window_exception_days,
        potential_ics_c as potential_ics,
        total_overdue_eor_work_invoices_usd_c as total_overdue_eor_work_invoices_usd,
        annual_revenue,
        unused_prepaid_credits_c as unused_prepaid_credits_usd,

        -- Booleans
        is_reseller_c as is_reseller,
        high_potential_account_c as is_high_potential_account,
        opted_out_of_reference_participation_c as is_opted_out_of_reference_participation,
        has_active_reference_c as has_active_reference,
        opted_out_of_client_testimonial_c as is_opted_out_of_client_testimonial,

        --Dates
        crediting_window_start_date_c as crediting_window_start_date,
        crediting_window_end_date_c as crediting_window_end_date,
        adjusted_crediting_window_end_date_c as adjusted_crediting_window_end_date,
        crediting_window_start_date_gp_c as crediting_window_start_date_gp,
        crediting_window_end_date_gp_c as crediting_window_end_date_gp,
        crediting_window_start_date_deel_hr_c as crediting_window_start_date_deel_hr,
        crediting_window_end_date_deel_hr_c as crediting_window_end_date_deel_hr,
        bda_account_status_date_c as bda_account_status_date,
        crunchbase_latest_round_date_c as crunchbase_latest_round_date,
        overdue_eor_invoice_expected_payment_c as overdue_eor_invoice_expected_payment_date,
        last_saa_s_revenue_date_c as last_saas_revenue_date,
        active_reference_date_c as active_reference_date,
        inactive_reference_date_c as inactive_reference_date,
        am_ae_handoff_date_c as am_ae_handoff_date,

        -- Timestamps
        created_date as account_created_at,

        -- Demandbase Fields
        engagio_status_c as demandbase_journey_stage_status,
        engagio_pipeline_predict_score_c as demandbase_pipeline_prediction_score,
        engagio_qualification_score_c as demandbase_qualification_score,

        --Enrichment Fields from Third Party tools
        --IDs
        try_to_numeric(enriched_account_id_c) as zoominfo_id,
        crunchbase_uuid_c as crunchbase_id,
        enr_cognism_id_c as cognism_id,
        duns_c as duns_and_bradstreet_id,
        deel_it_csm_c as deel_it_csm_id,

        --website
        lower(enriched_account_website_c) as zoominfo_sfdc_website,
        lower(d_b_domain_c) as duns_and_bradstreet_website,
        lower(crunchbase_website_c) as crunchbase_website,
        null as cognism_website,
        null as revops_website,
        --country
        enriched_account_country_c as zoominfo_country,
        d_b_primary_address_c as duns_and_bradstreet_country,
        enr_company_hq_country_c as cognism_country,
        country_rev_ops_picklist_c as revops_country,
        country_data_vendor_c as vendor_country,
        --employees
        employee_count_c as sfdc_employees,
        number_of_employees as sfdc_2_employees,
        enriched_employee_count_c as zoominfo_employees,
        d_b_employees_number_c as duns_and_bradstreet_employees,
        crunchbase_number_of_employees_crunchbase_c as crunchbase_employees,
        employee_count_rev_ops_c as revops_employees,
        employee_count_data_vendor_c as vendor_employees,
        --industry
        sic_code_c as sfdc_sic,
        industry_data_vendor_c as vendor_industry,
        d_b_industry_c as duns_and_bradstreet_industry,
        null as crunchbase_industry,
        null as cognism_industry,
        industry_rev_ops_c as revops_industry,

        -- funding
        recent_funding_amount_c as pitchbook_latest_funding_amount,
        recent_funding_date_c as pitchbook_latest_funding_date,
        recent_funding_round_c as pitchbook_latest_funding_round,
        total_funding_c as pitchbook_total_funding,
        total_funding_amount_c as pitchbook_total_funding_amount,
        annual_revenue_data_vendor_c as annual_revenue_data_vendor,
        founded_year_data_vendor_c as founded_year_data_vendor,
        total_funding_data_vendor_c as total_funding_data_vendor,
        last_funding_amount_data_vendor_c as last_funding_amount_data_vendor,
        last_funding_date_data_vendor_c as last_funding_date_data_vendor,
        number_of_locations_data_vendor_c as number_of_locations_data_vendor,
        funding_round_data_vendor_c as funding_round_data_vendor,
        ownership_type_data_vendor_c as ownership_type_data_vendor,
        employee_growth_year_1_data_vendor_c as employee_growth_year_1_data_vendor,
        employee_growth_year_2_data_vendor_c as employee_growth_year_2_data_vendor


    from {{ source('salesforce', 'account') }}
    where
        not is_deleted
        and not _fivetran_deleted
)

select * from final
