-- stg_cognism_account_user

{{ config(
    materialized = 'view',
    schema = 'api',
    tags = ['salesforce']
) }}

with final as (
    select
        --IDs
        cognism_id as cognism_account_user_id,
        unique_key as salesforce_prospect_id,
        account:id::string as cognism_account_id,

        --STRINGs
        firstname as cognism_prospect_first_name,
        lastname as cognism_prospect_last_name,
        email:address::string as cognism_prospect_email,
        linkedinurl as cognism_prospect_linkedin_url,

        city as cognism_prospect_city,
        country as cognism_prospect_country,
        state as cognism_prospect_state,
        zip as cognism_prospect_zip,

        directphonenumbers:number::string as cognism_prospect_direct_phone_number,
        mobilephonenumbers:number::string as cognism_prospect_mobile_phone_number,

        jobtitle as cognism_prospect_job_title,
        jobfunction[0]::string as cognism_prospect_job_function,
        managementlevel as cognism_prospect_management_level,

        --JSONs
        education as cognism_prospect_education,
        skills as cognism_prospect_skills,
        previousaccounts as cognism_prospect_previous_accounts,

        --TIMESTAMPs
        positionstartdate as cognism_prospect_current_position_start_date,
        to_date(jobjoinevent[0]:date::string, 'DD.MM.YYYY') as cognism_prospect_latest_position_start_date,
        to_date(jobleaveevent[0]:date::string, 'DD.MM.YYYY') as cognism_prospect_latest_position_end_date,
        enriched_at as cognism_prospect_enriched_at

    from {{ source('salesforce_enrichment','cognism_enriched_salesforce_account_users') }}
)

select * from final
