-- stg_salesforce_legalpad__lead.sql

{{
  config(
    materialized = 'view',
    schema = 'salesforce_legalpad',
    tags = ['legalpad']
  )
}}

with
    source as (
        select
            -- ids
            id as lead_id,
            owner_id,
            created_by_id,
            individual_id,
            sdr_owner_c,
            last_modified_by_id,
            converted_account_id,
            converted_contact_id,
            converted_opportunity_id,
            recommended_by_c,

            -- strings
            city,
            name,
            email,
            phone,
            state,
            title,
            status,
            street,
            company,
            country,
            website,
            industry,
            last_name,
            first_name,
            lead_source,
            postal_code,
            salutation,
            description,
            education_c,
            visa_type_c as visa_type,
            lead_stage_c as lead_stage,
            no_show_cp_c as no_show_cp,
            sdr_status_c as sdr_status,
            founder_owner_c,
            job_title_new_c,
            accelerator_program_c,
            years_of_experience_c,
            accelerator_picklist_c,
            last_distro_route_cp_c as last_distro_route_cp,
            lead_s_state_province_c,
            type_of_advertisement_c as type_of_advertisement,
            amount_raised_picklist_c,
            meeting_scheduled_date_c as meeting_scheduled_date,
            referred_by_first_name_c,
            citizenship_nationality_c as citizenship_nationality,
            press_coverage_question_c,
            company_s_state_province_c,
            immigration_status_history_c as immigration_status_history,
            critical_employee_question_c,
            original_source_drilldown_1_c as original_source_drilldown_1,
            original_source_drilldown_2_c as original_source_drilldown_2,
            original_source_drilldown_3_c as original_source_drilldown_3,
            original_source_drilldown_4_c as original_source_drilldown_4,
            fundraising_most_recent_round_c,
            how_did_you_discover_legalpad_c as how_did_you_discover_legalpad,
            which_social_media_platform_from_c as which_social_media_platform_from,
            fundraising_most_recent_round_conv_c,
            other_how_did_you_discover_legalpad_c as other_how_did_you_discover_legalpad,
            have_you_published_scholarly_articles_c,
            can_we_ask_you_about_your_salary_and_equ_c,
            have_you_ever_been_selected_to_judge_the_c,
            what_is_the_highest_salary_you_ve_ever_h_c,
            what_s_the_highest_value_of_the_equity_y_c,
            lead_s_city_c,
            meeting_type_cp_c as meeting_type_cp,
            original_source_c as original_source,
            salesforce_sync_c,
            chilipiper_queue_c as chilipiper_queue,
            eu_resident_gdpr_c,
            linkedin_profile_c,
            referrer_s_email_c,
            booking_status_cp_c as booking_status_cp,
            chilipiper_router_c as chilipiper_router,
            company_s_country_c,
            import_identifier_c,
            techstars_program_c,
            distro_assigned_cp_c as distro_assigned_cp,
            how_can_we_help_c as how_can_we_help,
            company_s_city_c,
            lead_s_country_c,
            venture_backed_c,
            email_bounced_reason,

            -- booleans
            student_c as is_student,
            is_converted,
            has_opted_out_of_email as is_opted_out_of_email,

            -- numerics
            annual_revenue,
            lead_score_c as lead_score,
            lead_number_c as lead_number,
            company_size_c as company_size,
            amount_raised_c,
            number_of_employees,
            lead_score_for_eb_2_c as lead_score_for_eb_2,
            sdr_lead_score_c as sdr_lead_score,

            -- dates
            created_date,
            converted_date,
            system_modstamp,
            last_viewed_date,
            email_bounced_date,
            last_activity_date,
            last_modified_date,
            last_referenced_date

        from {{ source("salesforce_legalpad", "lead") }}
        where is_deleted = false
    )

select *
from source
