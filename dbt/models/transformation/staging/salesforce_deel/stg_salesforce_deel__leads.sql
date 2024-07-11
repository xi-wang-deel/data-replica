-- stg_salesforce_deel__leads.sql

{{ config(
    materialized = 'view',
    schema = 'salesforce_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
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

        -- Strings
        name,
        email,
        industry,
        title,
        country as country_name, -- TODO: Try to get SF to track country code
        company,
        website,
        phone,
        status,
        unqualified_sub_reason_c as sub_status,
        lead_status_details_c as status_details,
        lead_source_category_v_2_c as lead_source_category,
        case
            when lead_source_category_v_2_c = 'Inbound-Marketing' and lead_source_v_2_c != 'Inbound-Deel-Website'
                then 'Marketing'
            else lead_source_v_2_c
        end as lead_source,
        iff(
            lead_source_category_v_2_c = 'Inbound-Marketing' and lead_source_asset_v_2_c not in ('Demo', 'Content Download'),
            null,
            lead_source_asset_v_2_c
        ) as lead_source_assets,
        iff(lead_source_category_v_2_c = 'Inbound-Marketing', null, lead_source_detail_v_2_c) as lead_source_details,
        case
            when lead_source_category_v_2_c = 'Inbound-Product' and lead_source_v_2_c = 'Self-Sign-Up' then 'self-signup'
            when lead_source_category_v_2_c = 'Inbound-Product' and lead_source_v_2_c = 'In-App' then 'in-app'
            when lead_source_category_v_2_c = 'Inbound-Marketing' and lead_source_v_2_c = 'Organic' then 'organic'
        end as organic_lead_source,
        partner_lead_source_c as partner_lead_source,
        inbound_product_interest_c as inbound_product_interest,
        no_of_contractors_c as lead_company_size,
        case
            when no_of_contractors_c in ('1-50', '51-200') then 'SMB'
            when no_of_contractors_c = '201-2000' then 'MM'
            when no_of_contractors_c = '2000+' then 'ENT'
            else 'other'
        end as lead_company_size_segment,
        frontier_score_c as frontier_score,
        email_validation_detail_c as email_validation_detail,

        -- Ints
        of_scheduled_demos_c as num_scheduled_demos,
        of_completed_demos_c as num_completed_demos,

        -- Booleans
        no_show_cp_c as is_no_show,
        do_not_contact_c as is_do_not_contact,
        has_opted_out_of_email,
        email_valid_c as is_email_valid,

        -- Timestamps
        created_date as lead_created_at,
        last_marketing_engagement_date_c as marketing_engaged_date,
        mql_date_c as marketing_qualified_at,
        mql_reason_c as mql_reason,
        sales_ready_lead_date_c::date as sales_ready_date,
        sales_working_date_c as sales_working_at,
        first_demo_date_c as first_demo_date,
        first_demo_occurred_c::date as first_demo_occurred_date,
        last_activity_date,
        nurture_date_c as nurtured_at

    from {{ source('salesforce', 'lead') }}

    where
        name not ilike '%test%'
        and email is not null
        and email not ilike '%test%'
        and email not ilike '%deel%'
        and is_deleted = false
)

select * from final
