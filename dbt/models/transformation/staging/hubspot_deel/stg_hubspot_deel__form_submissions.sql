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
        property_field_amp_session_id_0_1_e6be297d as amp_session_id,
        property_field_cq_req_id_0_1_1874fc11 as cq_req_id,

        -- Strings
        lower(property_field_utm_medium_0_1_84d6d71b) as utm_medium,
        lower(property_field_utm_source_0_1_58ee4c81) as utm_source,
        lower(property_field_funnel_type_0_1_23d89ffe) as funnel_type,
        lower(property_field_lead_source_detail_0_1_e6375deb) as lead_source_detail,
        lower(property_field_email_0_1_877e70ef) as email,
        lower(property_hs_page_url) as page_url,
        parse_url(page_url, 1) as page_url_struct,
        page_url_struct:host::string as page_host,
        page_url_struct:path::string as page_path,


        -- Timestamps
        property_hs_timestamp as form_submitted_at
    from {{ source('hubspot_deel_data_share', 'objects_form_submissions') }}
)

select * from final
