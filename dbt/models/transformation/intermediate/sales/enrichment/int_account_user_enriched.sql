--int_account_user_enriched.sql

{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['salesforce']
  )
}}

with department_mapping as (
    select * from {{ ref('enrichment_department_mapping') }}
),

zoominfo_contacts as (
    select * from {{ ref('stg_zoominfo_deel__contacts') }}
),

cognism_contacts as (
    select
        cau.*,
        dm.department_enriched as cognism_department_enriched
    from {{ ref('int_cognism_account_user') }} as cau
        left join department_mapping as dm
            on lower(cau.cognism_prospect_job_function) = lower(dm.deel_admin_department)
),

deel_admin_profiles as (
    select * from {{ ref('stg_deel_public__organization_profiles') }}
),

admin_salesforce_accounts as (
    select * from {{ ref('stg_deel_public__salesforce_accounts') }}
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
    select *
    from
        zoominfo_contacts
    qualify 1 = row_number() over (partition by zoominfo_email order by zoominfo_latest_exported_at desc)
),

revenue as (
    select * from {{ ref('fact_revenues_base') }}
),

revenue_streams as (
    select * from {{ ref('stg_deel_revenue__revenue_streams') }}
),

-- Extract dates where each account had revenue
revenue_by_date as (
    select
        r.account_id,
        r.revenue_date
    from revenue as r
        inner join revenue_streams as rs
            on r.revenue_stream_id = rs.revenue_stream_id
    where rs.is_saas
    group by 1, 2
),

last_revenue_date as (
    select
        au.account_user_id,
        -- last revenue date before account user creation
        max(rbd.revenue_date) as max_account_revenue_date
    from account_users as au
        left join revenue_by_date as rbd
            on
                au.account_id = rbd.account_id
                and rbd.revenue_date < au.account_user_created_at::date
    group by 1
),

amplitude_cities as (
    select
        profile_id,
        max_by(country, event_at) as country,
        max_by(city, event_at) as city
    from amplitude_events
    group by 1
),

organization_profiles as (
    select
        op.profile_id,
        dm.department_enriched,
        op.job_title
    from {{ ref('stg_deel_public__organization_profiles') }} as op
        left join department_mapping as dm
            on op.department = dm.deel_admin_department
    qualify 1 = row_number() over (partition by op.profile_id order by op.updated_at desc)
),

final as (
    select
        -- IDs
        au.account_user_id,
        au.account_id,
        au.contact_id,
        au.lead_id,
        au.sdr_owner_id,
        au.owner_id,
        au.deel_client_profile_id,

        --Strings
        au.account_user_email,
        au.sdr_owner_name,
        au.partner_lead_source,
        au.utm_source,
        au.utm_medium,
        au.utm_campaign,
        au.utm_content,
        au.utm_term,
        au.utm_place,
        coalesce(zc.zoominfo_first_name, cc.cognism_prospect_first_name, au.account_user_first_name) as first_name_enriched,
        coalesce(zc.zoominfo_last_name, cc.cognism_prospect_last_name, au.account_user_last_name) as last_name_enriched,
        coalesce(op.job_title, zc.zoominfo_job_title, cc.cognism_prospect_job_title, dep.job_title) as job_title_enriched,
        coalesce(zc.zoominfo_management_level, cc.cognism_prospect_management_level) as management_level_enriched,
        coalesce(zc.zoominfo_direct_phone_number, cc.cognism_prospect_direct_phone_number, au.account_user_phone_number)
            as direct_phone_number_enriched,
        coalesce(zc.zoominfo_mobile_phone_number, cc.cognism_prospect_mobile_phone_number) as mobile_phone_number_enriched,
        coalesce(op.department_enriched, zc.zoominfo_department, cc.cognism_department_enriched, dm.department_enriched) as department_enriched,
        au.account_user_email_domain,

        --prevent mismatch in address
        case when zc.zoominfo_country is not null then zc.zoominfo_street end as street_enriched,
        case
            when zc.zoominfo_country is not null then zc.zoominfo_city
            when cc.cognism_prospect_country is not null then cc.cognism_prospect_city
            when ac.country is not null then ac.city
        end as city_enriched,

        case
            when zc.zoominfo_country is not null then zc.zoominfo_state
            when cc.cognism_prospect_country is not null then cc.cognism_prospect_state
        end as state_enriched,

        case
            when zc.zoominfo_country is not null then zc.zoominfo_zip_code
            when cc.cognism_prospect_country is not null then cc.cognism_prospect_zip
        end as zip_code_enriched,

        coalesce(zc.zoominfo_country, cc.cognism_prospect_country, ac.country) as country_enriched,
        c.sub_region as sub_region_enriched,
        c.deel_region as region_enriched,


        coalesce(zc.zoominfo_linkedin_profile_url, cc.cognism_prospect_linkedin_url) as linkedin_profile_url_enriched,
        coalesce(zc.zoominfo_account_website, cc.cognism_account_website) as account_website_enriched,
        dep.role as admin_role_enriched,
        au.account_user_status,
        cc.cognism_prospect_education as education_list_enriched,
        cc.cognism_prospect_skills as skills_list_enriched,
        cc.cognism_prospect_previous_accounts as previous_accounts_list_enriched,
        date_from_parts(
            regexp_substr(cc.cognism_prospect_current_position_start_date, '\\d{4}'),
            coalesce(month(to_date(regexp_substr(cc.cognism_prospect_current_position_start_date, '^[A-Za-z]+') || '-01', 'MMMM-DD')), 1), 1
        ) as hire_date_enriched,
        iff(
            datediff('days', lrd.max_account_revenue_date, au.account_user_created_at::date) <= 180, 'existing', 'new'
        ) as account_user_lifecycle_status,
        zc.zoominfo_contact_id is not null as is_zoominfo_enriched,
        cc.salesforce_prospect_id is not null as is_cognism_enriched,
        ac.profile_id is not null as is_amplitude_enriched,
        op.profile_id is not null as is_org_profile_enriched,
        au.never_bounce_status,

        au.account_user_created_at,
        au.lead_created_at,
        au.contact_created_at,
        au.never_bounce_verified_at
    from
        account_users as au
        left join zoominfo_contacts_accounts as zc
            on
                au.account_user_email = zc.zoominfo_email
        left join cognism_contacts as cc
            on
                coalesce(au.lead_id, au.contact_id) = cc.salesforce_prospect_id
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
            on country_enriched = c.name
        left join last_revenue_date as lrd
            on au.account_user_id = lrd.account_user_id
        left join organization_profiles as op
            on au.deel_client_profile_id = op.profile_id
)

select * from final
