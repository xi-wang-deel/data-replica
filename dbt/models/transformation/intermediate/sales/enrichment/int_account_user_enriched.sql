--int_account_user_enriched.sql

{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['salesforce']
  )
}}

with zoominfo_contacts as (
    select * from {{ ref('stg_zoominfo_deel__contacts') }}
),

deel_admin_profiles as (
    select * from {{ ref('stg_deel_public__organization_profiles') }}
),

admin_salesforce_accounts as (
    select * from {{ ref('stg_deel_public__salesforce_accounts') }}
),

department_mapping as (
    select * from {{ ref('enrichment_department_mapping') }}
),

salesforce_accounts as (
    select * from {{ ref('stg_salesforce_deel__accounts') }}
),

account_users as (
    select * from {{ ref('int_account_users') }}
),

amplitude_events as (
    select * from {{ ref('int_amplitude_events') }}
),

countries as (
    select * from {{ ref('stg_seeds_countries') }}
),

zoominfo_contacts_accounts as (
    select
        zc.*,
        sa.account_id
    from
        zoominfo_contacts as zc
        inner join salesforce_accounts as sa
            on zc.zoominfo_company_id = sa.zoominfo_id
),

amplitude_cities as (
    select
        profile_id,
        max_by(city, event_at) as city
    from amplitude_events
    group by 1
),

final as (
    select
        -- IDs
        au.account_user_id,

        --Strings
        au.account_user_email,
        coalesce(zc.zoominfo_first_name, au.account_user_first_name) as first_name_enriched,
        coalesce(zc.zoominfo_last_name, au.account_user_last_name) as last_name_enriched,
        coalesce(zc.zoominfo_job_title, dep.job_title) as job_title_enriched,
        zc.zoominfo_management_level as management_level_enriched,
        coalesce(zc.zoominfo_direct_phone_number, au.account_user_phone_number) as direct_phone_number_enriched,
        zc.zoominfo_mobile_phone_number as mobile_phone_number_enriched,
        coalesce(zc.zoominfo_department, dm.department_enriched) as department_enriched,
        zc.zoominfo_street as street_enriched,
        coalesce(zc.zoominfo_city, ac.city) as city_enriched,
        zc.zoominfo_state as state_enriched,
        zc.zoominfo_zip_code as zip_code_enriched,
        zc.zoominfo_country as country_enriched,
        c.deel_region as region_enriched,
        c.sub_region as sub_region_enriched,
        zc.zoominfo_linkedin_profile_url as linkedin_profile_url_enriched,
        zc.zoominfo_account_website as account_website_enriched,
        dep.role as admin_role_enriched,
        au.account_user_status
    from
        account_users as au
        left join zoominfo_contacts_accounts as zc
            on
                au.account_user_email = zc.zoominfo_email
                and au.account_id = zc.account_id
        left join admin_salesforce_accounts as asa
            on au.account_id = asa.sf_account_id
        left join deel_admin_profiles as dep
            on
                au.deel_client_profile_id = dep.profile_id
                and asa.organization_id = dep.organization_id
        left join department_mapping as dm
            on dep.department = dm.deel_admin_department
        left join amplitude_cities as ac
            on au.deel_client_profile_id = ac.profile_id
        left join countries as c
            on zc.zoominfo_country = c.name
)

select * from final
