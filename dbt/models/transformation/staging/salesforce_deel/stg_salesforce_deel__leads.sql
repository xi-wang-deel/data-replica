-- stg_salesforce_deel__leads

{{ config(
    materialized = 'view',
    schema = 'salesforce_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        -- IDs
        id as lead_id,
        converted_contact_id as contact_id,
        converted_opportunity_id as opportunity_id,
        hubspot_id_c as hubspot_id,
        owner_id,
        sdr_owner_user_c as lead_sdr_owner_id,
        qualifying_sdr_c as qualifying_sdr_id,
        heap_id_c as heap_id,
        case
            when amp_sessions_id_c = 'deleted' then null
            when amp_sessions_id_c like '% | %' then split_part(amp_sessions_id_c, ' | ', 1)
            else split_part(amp_sessions_id_c, '%20%7C%20', 1)
        end as amplitude_session_id,
        case
            when amp_sessions_id_c like '% | %' then split_part(amp_sessions_id_c, ' | ', 2)
            else split_part(amp_sessions_id_c, '%20%7C%20', 2)
        end as amplitude_device_id,
        hash_email_id_c as hashed_email_id,
        enr_cognism_id_c as cognism_id,

        -- Strings
        nullif(first_name, '[not provided]') as first_name,
        nullif(last_name, '[not provided]') as last_name,
        nullif(name, '[not provided]') as name,
        linked_in_url_c as linkedin_url,
        email,
        split_part(email, '@', 2) as email_domain,
        industry,
        title,
        country as country_name,
        country_iso_code_c as country_code,
        company,
        website,
        phone,
        status,
        unqualified_sub_reason_c as sub_status,
        lead_status_details_c as status_details,
        lead_source_category_v_2_c as lead_source_category,
        lead_source_v_2_c as lead_source,
        lead_source_asset_v_2_c as lead_source_assets,
        lead_source_detail_v_2_c as lead_source_details,
        case
            when lead_source_category_v_2_c = 'Inbound-Product' and lead_source_v_2_c = 'Self-Sign-Up' then 'self-signup'
            when lead_source_category_v_2_c = 'Inbound-Product' and lead_source_v_2_c = 'In-App' then 'in-app'
            when lead_source_category_v_2_c = 'Inbound-Marketing' and lead_source_v_2_c = 'Organic' then 'organic'
        end as organic_lead_source,
        partner_lead_source_c as partner_lead_source,
        products_of_interest_c as products_of_interest,
        inbound_product_interest_c as inbound_product_interest,
        mql_product_category_c as mql_product_category,
        mql_type_gtm_c as mql_type,
        no_of_contractors_c as lead_company_size,
        case
            when no_of_contractors_c in ('1-50', '51-200') then 'SMB'
            when no_of_contractors_c = '201-2000' then 'MM'
            when no_of_contractors_c = '2000+' then 'ENT'
            else 'other'
        end as lead_company_size_segment,
        frontier_score_c as frontier_score,
        email_validation_detail_c as email_validation_detail,
        mql_reason_c as mql_reason,
        lower(replace(mql_reason_details_c, '"', '')) as mql_reason_details,
        utm_campaign_c as utm_campaign,
        coalesce(utm_medium_c, utm_source_c, utm_campaign_c, utm_content_c, utm_term_c, utm_place_c) is null as has_null_utm_params,
        case
            when lead_source_category_v_2_c = 'Inbound-Product' and lead_source_v_2_c = 'Self-Sign-Up' and has_null_utm_params = true
                then 'self-signup'
            when lead_source_category_v_2_c = 'Inbound-Product' and lead_source_v_2_c = 'In-App' and has_null_utm_params = true
                then 'in-app'
            when lead_source_category_v_2_c = 'Inbound-Marketing' and lead_source_v_2_c = 'Organic' and has_null_utm_params = true
                then 'organic'
            when lead_source_category_v_2_c = 'Inbound-Marketing' and lead_source_v_2_c is null
                then 'direct'
            else utm_medium_c
        end as utm_medium,
        case
            when lead_source_category_v_2_c = 'Inbound-Product' and lead_source_v_2_c = 'Self-Sign-Up' and has_null_utm_params = true
                then 'self-signup'
            when lead_source_category_v_2_c = 'Inbound-Product' and lead_source_v_2_c = 'In-App' and has_null_utm_params = true
                then 'in-app'
            when lead_source_category_v_2_c = 'Inbound-Marketing' and lead_source_v_2_c = 'Organic' and has_null_utm_params = true
                then 'organic'
            when lead_source_category_v_2_c = 'Inbound-Marketing' and has_null_utm_params = true
                then 'direct'
            else utm_source_c
        end as utm_source,
        utm_content_c as utm_content,
        utm_term_c as utm_term,
        utm_place_c as utm_place,
        meeting_type_cp_c as meeting_type_booked,
        booking_status_cp_c as demo_booking_status,
        department_data_vendor_c as vendor_department,
        education_data_vendor_c as vendor_education,
        hire_date_data_vendor_c as vendor_hire_date,
        job_title_data_vendor_c as vendor_job_title,
        linkedin_url_data_vendor_c as vendor_linkedin_url,
        location_data_vendor_c as vendor_location,
        phone_number_data_vendor_c as vendor_phone_number,
        previous_company_data_vendor_c as vendor_previous_company,
        seniority_data_vendor_c as vendor_seniority,
        skills_data_vendor_c as vendor_skills,
        --         city_data_vendor_c as vendor_city, -- commented out as we don't have access to the field yet, will add back shortly
        never_bounce_status_c as never_bounce_status,

        -- Ints
        of_scheduled_demos_c as num_scheduled_demos,
        of_completed_demos_c as num_completed_demos,

        -- Booleans
        no_show_cp_c as is_no_show,
        do_not_contact_c as is_do_not_contact,
        has_opted_out_of_email,
        email_valid_c as is_email_valid,
        is_converted,

        -- Dates
        last_marketing_engagement_date_c as marketing_engaged_date,
        sales_ready_lead_date_c::date as sales_ready_date,
        first_demo_date_c as first_demo_date,
        first_demo_occurred_c::date as first_demo_occurred_date,
        last_activity_date,
        sal_date_c as sales_accepted_date,

        -- Timestamps
        created_date as lead_created_at,
        mql_date_c as marketing_qualified_at,
        sales_ready_lead_date_c as sales_ready_at,
        sales_working_date_c as sales_working_at,
        nurture_date_c as nurtured_at,
        marketing_engaged_date_c as marketing_engaged_at,
        never_bounce_verified_date_c as never_bounce_verified_at

    from {{ source('salesforce', 'lead') }}
    where
        name not ilike '%test%'
        -- both first and last name shouldn't be 1 char at the same time
        and (len(first_name) > 1 or len(last_name) > 1)
        and coalesce(first_name, '') != coalesce(last_name, '')
        and not email ilike any ('%test%', '%deel%')
        and is_deleted = false
)

select * from final
