-- stg_zoominfo_deel__contacts

{{ config(
    materialized = 'table',
    schema = 'zoominfo_deel',
    tags = ['salesforce']
) }}

with final as (
    select
        -- IDs
        unique_key,
        "ZoomInfo Contact ID" as zoominfo_contact_id, -- noqa
        "ZoomInfo Company ID" as zoominfo_company_id, -- noqa

        -- Strings
        "Email Address" as zoominfo_email, -- noqa
        "First Name" as zoominfo_first_name, -- noqa
        "Last Name" as zoominfo_last_name, -- noqa
        "Job Title" as zoominfo_job_title, -- noqa
        "Management Level" as zoominfo_management_level, -- noqa
        "Direct Phone Number" as zoominfo_direct_phone_number, -- noqa
        "Mobile phone" as zoominfo_mobile_phone_number, -- noqa
        "Department" as zoominfo_department, -- noqa
        "Person Street" as zoominfo_street, -- noqa
        "Person City" as zoominfo_city, -- noqa
        "Person State" as zoominfo_state, -- noqa
        "Person Zip Code" as zoominfo_zip_code, -- noqa
        "Country" as zoominfo_country, -- noqa
        "LinkedIn Contact Profile URL" as zoominfo_linkedin_profile_url, -- noqa
        "Website" as zoominfo_account_website, -- noqa

        -- Timestamps
        "Latest Exported Date" as zoominfo_latest_exported_at -- noqa

    from {{ ref('zoominfo_contacts_under_management') }}
    where dbt_valid_to is null
    qualify row_number() over (partition by unique_key order by "Latest Exported Date" desc) = 1 -- noqa
)

select * from final
