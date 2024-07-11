-- stg_salesforce_deel__contacts.sql

{{ config(
    materialized = 'view',
    schema = 'salesforce_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        -- IDs
        id as contact_id,
        account_id,
        hubspot_id_c as hubspot_id,
        owner_id,
        sdr_account_owner_c as contact_sdr_owner_id,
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
        title,
        mailing_country as country_name, -- TODO: Try to get SF to track country code
        phone,
        contact_status_c as status,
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
        inbound_product_interest_c as inbound_product_interest,
        partner_lead_source_c as partner_lead_source,
        contact_status_details_c as status_details,
        sub_status_details_c as sub_status,
        team_size_segment_c as contact_company_size,
        case
            when team_size_segment_c in ('1-50', '51-200') then 'SMB'
            when team_size_segment_c = '201-2000' then 'MM'
            when team_size_segment_c = '2000+' then 'ENT'
            else 'other'
        end as contact_company_size_segment,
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
        created_date as contact_created_at,
        last_marketing_engagement_date_c as marketing_engaged_date,
        mql_date_c as marketing_qualified_at,
        mql_reason_c as mql_reason,
        sales_ready_lead_date_c::date as sales_ready_date,
        sales_working_date_c as sales_working_at,
        first_demo_date_c as first_demo_date,
        first_demo_occurred_c::date as first_demo_occurred_date,
        last_activity_date,
        nurture_date_c as nurtured_at

    from {{ source('salesforce', 'contact') }}

    where
        name not ilike '%test%'
        and email not ilike '%test%'
        and email not ilike '%deel%'
        and is_deleted = false
)

select * from final
