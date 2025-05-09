-- cih_organizations_profiles

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'client_intelligence_hub',
    tags = ['client_intelligence_hub']
) }}

with final as (

    select
        a.organization_id,
        au.account_user_id as organization_profile_id,
        concat(au.first_name_enriched,' ',au.last_name_enriched) as profile_name,
        au.account_user_email as profile_email,
        au.job_title_enriched as profile_job_title,
        au.department_enriched as profile_department,
        au.management_level_enriched as profile_management_level,
        au.mobile_phone_number_enriched as profile_mobile_phone_number,
        au.linkedin_profile_url_enriched as profile_linkedin_url,
        au.country_enriched as profile_country
    from {{ ref('int_account_user_enriched') }} as au
        left join {{ ref('stg_deel_public__salesforce_accounts') }} as a
            on au.account_id = cast(a.salesforce_accounts_id as string)
    where au.admin_role_enriched = 'ORGANIZATION_ADMIN'
)

select *
from final
order by organization_id
