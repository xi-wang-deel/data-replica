{{ config(
    materialized = "incremental",
    schema = "heap",
    tags = ["daily", "heap"],
    unique_key = "heap_event_id"
) }}

select
    user_id as heap_user_id,
    event_id as heap_event_id,
    concat(event_area, ' - ', event_category, ' - ', event_product, ' - ', event_action) as event_name,
    time as event_timestamp,
    session_id as heap_session_id,
    session_time as heap_session_timestamp,
    library as heap_library,
    platform as heap_operation_system,
    device_type as heap_device_type,
    browser as heap_browser,
    country as heap_country,
    region as heap_region,
    city as heap_city,
    ip as heap_ip,
    referrer as heap_referrer,
    landing_page as heap_landing_page,
    landing_page_query as heap_landing_page_query,
    utm_source as heap_utm_source,
    utm_campaign as heap_utm_campaign,
    utm_medium as heap_utm_medium,
    utm_term as heap_utm_term,
    utm_content as heap_utm_content,
    domain as heap_domain,
    query as heap_domain_query,
    path as heap_page_path,
    hash as heap_page_hash,
    title as heap_page_title,
    heap_previous_page,

    --global parameters
    deel_internal as global_parameter_deel_internal,
    env as global_parameter_env,
    language as global_parameter_language,
    page_path as global_parameter_page_path,
    _user_id as global_parameter_user_id,
    version as global_parameter_version,
    account as global_parameter_account,
    profile_id as global_parameter_profile_id,

    -- mandatory event parameters
    event_area as parameter_event_area,
    event_category as parameter_event_category,
    event_product as parameter_event_product,
    event_action as parameter_event_action,

    --additional parameters
    error as parameter_error,
    _country as parameter_country,
    country_2 as parameter_country_2,
    country_3 as parameter_country_3,
    following_slide as parameter_following_slide,
    hashed_email as parameter_hashed_email,
    organization_id as parameter_organization_id,
    call_checkbox as parameter_call_checkbox,
    campaign_name as parameter_campaign_name,
    phone_number as parameter_phone_number,
    product_request as parameter_product_request,
    menu_button as parameter_menu_button,
    countries as parameter_countries,
    slide_name as parameter_slide_name,
    toggle as parameter_toggle,
    payroll_tool as parameter_payroll_tool,
    category as parameter_category,
    company_website as parameter_company_website,
    menu_dropdown as parameter_menu_dropdown,
    null as parameter_type_profile,
    work_email as parameter_work_email,
    company_name as parameter_company_name,
    salary as parameter_salary,
    previous_slide as parameter_previous_slide,
    partner_name as parameter_partner_name,
    contract_type as parameter_contract_type,
    plugin as parameter_plugin,
    skill_level as parameter_skill_level,
    social as parameter_social,
    perk_company_name as parameter_perk_company_name
from
    {{ source('heap', 'interaction') }}
{% if is_incremental() %}
where time > (select max(event_timestamp) from {{ this }})
{% endif %}