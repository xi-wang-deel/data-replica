-- stg_hubspot_deel__form_submissions

{{
  config(
    materialized = 'view',
    schema = 'hubspot_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        -- IDs
        objectid as form_submission_id,
        property_hs_form_id as form_id,
        property_field_cq_req_id_0_1_1874fc11 as cq_req_id,

        -- Strings
        lower(property_field_funnel_type_0_1_23d89ffe) as funnel_type,
        lower(property_field_lead_source_detail_0_1_e6375deb) as lead_source_detail,
        lower(property_field_lead_source_detail_v2_0_1_f245c266) as lead_source_detail_v2,
        lower(property_field_partner_lead_source__c_0_1_89947868) as partner_lead_source,
        lower(property_field_email_0_1_877e70ef) as email,
        lower(coalesce(
            property_field_inbound_product_s__intere_0_1_a53ec0ff,
            nullif(property_field_what_product_are_you_inte_0_1_ed759f1d, 'I''m not sure')
        )) as products_of_interest,
        lower(property_hs_page_url) as page_url,
        parse_url(page_url, 1) as page_url_struct,
        page_url_struct:host::string as page_host,
        page_url_struct:path::string as page_path,
        page_url_struct:parameters:utm_campaign::varchar as utm_campaign,
        page_url_struct:parameters:utm_medium::varchar as utm_medium,
        page_url_struct:parameters:utm_source::varchar as utm_source,
        page_url_struct:parameters:utm_content::varchar as utm_content,
        page_url_struct:parameters:utm_term::varchar as utm_term,
        page_url_struct:parameters:utm_place::varchar as utm_place,
        page_url_struct:parameters:campaign_name::varchar as campaign_name,
        regexp_substr(page_path, '/([^/]+)/?$', 1, 1, '', 1) as content_name,
        trim(replace(replace(page_path, '-redesign', ''), '-', '_'), '/') as growth_tool_name,

        -- Timestamps
        property_hs_timestamp as form_submitted_at
    from {{ source('hubspot_deel_data_share', 'objects_form_submissions') }}
)

select * from final
