-- int_account_enriched

{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['salesforce']
  )
}}

with accounts as (
    select *
    from {{ ref('stg_salesforce_deel__accounts') }}
),

users as (
    select * from {{ ref('int_salesforce_users') }}
),

accounts_admin as (
    select * from {{ ref('stg_deel_public__salesforce_accounts') }}
),

websites as (
    select *
    from {{ ref('int_account_enriched_website') }}
),

employees as (
    select *
    from {{ ref('int_account_enriched_num_employees') }}
),

country as (
    select *
    from {{ ref('int_account_enriched_country') }}
),

users as (
    select * from {{ ref('int_salesforce_users') }}
),

account_team_members as (
    select * from {{ ref('stg_salesforce_deel__account_team_members') }}
),

access_chains as (
    select
        atm.account_id,
        array_union_agg(split(u.access_email_route, ' / '))::varchar as account_access_email_chain
    from account_team_members as atm
        left join users as u
            on atm.user_id = u.user_id
    group by 1
),

firmographics as (
    select *
    from {{ ref('int_account_enriched_firmographics') }}
),

final as (
    select
        --IDs
        a.account_id,
        aa.organization_id,
        a.account_owner_id,
        a.sdr_owner_id,
        a.account_onboarding_manager_id,
        a.account_alliance_manager_id,
        a.record_type_id as account_record_type_id,
        a.partner_account_id,
        a.alliance_source_account_id,
        a.csm_id,
        a.account_main_poc_contact_id,
        a.bdr_account_owner_id,
        a.peo_obm_id,
        a.parent_account_id,
        a.hofy_organization_id,
        a.deel_it_sdr_account_owner_id,
        a.deel_it_solutions_consultant_id,
        a.mobility_sdr_account_owner_id,
        a.account_mobility_solutions_consultant_id,

        --Strings
        a.account_name,
        a.linkedin_url,
        a.revops_account_territory,
        w.account_website_clean as website,
        e.segment_enriched,
        e.sub_segment_enriched,
        case
            when e.sub_segment_enriched = 'SMB1' then '1. Lower SMB: 1-20'
            when e.sub_segment_enriched = 'SMB2' then '2. Upper SMB: 21-200'
            when e.sub_segment_enriched = 'MM' then '3. MM: 201-2000'
            when e.sub_segment_enriched in ('2000+', 'ENT') then '4. Ent: 2000+'
            else 'No SF Data'
        end as company_size_segment,
        e.num_employees_enriched_source,
        e.num_employees_sources_list,
        c.hq_country_iso_2_enriched,
        c.hq_country_name_enriched,
        c.sub_region_enriched,
        c.region_enriched,
        c.hq_country_iso_2_enriched_source,
        c.hq_country_iso_2_enriched_sources_list,
        ac.account_access_email_chain,
        f.industry_enriched,
        f.ownership_type_enriched,
        ao.name as account_owner_name,
        csm.name as csm_name,
        a.cs_customer_tier,
        a.account_csm_segment,

        --numeric
        e.num_employees_enriched,
        f.total_funding_amount_enriched,
        f.latest_funding_amount_enriched,
        f.year_founded_enriched,
        f.annual_revenue_enriched,
        f.job_openings_enriched,
        f.employee_growth_1_year_enriched,
        f.employee_growth_2_year_enriched,
        f.number_of_locations_enriched,
        f.marketing_budget_enriched,
        f.finance_budget_enriched,
        f.it_budget_enriched,
        f.hr_budget_enriched,

        --Timestamps
        a.account_created_at,
        f.latest_funding_date_enriched,
        f.latest_funding_round_enriched,
        f.last_enrichment_date,
        --remove data for when the enrichment happened before account creation
        --this is mainly linked to duplicate accounts
        a.account_created_at <= f.first_enrichment_date as enriched_after_creation,
        case when enriched_after_creation then f.first_enrichment_date end as first_enrichment_date,
        case when enriched_after_creation then f.first_enrichment_country_date end as first_enrichment_country_date,
        case when enriched_after_creation then f.first_enrichment_employee_date end as first_enrichment_employee_date,

        --enrichment dates per tool
        --linkedin
        f.linkedin_last_enrichment_date,
        case when enriched_after_creation then f.linkedin_first_enrichment_date end as linkedin_first_enrichment_date,
        case when enriched_after_creation then f.linkedin_first_enrichment_hq_date end as linkedin_first_enrichment_hq_date,
        case when enriched_after_creation then f.linkedin_first_enrichment_employee_date end as linkedin_first_enrichment_employee_date,

        --zoominfo
        f.zoominfo_last_enrichment_date,
        case when enriched_after_creation then f.zoominfo_first_enrichment_date end as zoominfo_first_enrichment_date,
        case when enriched_after_creation then f.zoominfo_first_enrichment_country_date end as zoominfo_first_enrichment_country_date,
        case when enriched_after_creation then f.zoominfo_first_enrichment_employees_date end as zoominfo_first_enrichment_employees_date,

        --cognism (no enrichment for HQ)
        f.cognism_last_enrichment_date,
        case when enriched_after_creation then f.cognism_first_enrichment_date end as cognism_first_enrichment_date,
        case when enriched_after_creation then f.cognism_first_enrichment_employee_date end as cognism_first_enrichment_employee_date
    from accounts as a

        left join accounts_admin as aa
            on a.account_id = aa.sf_account_id
        left join websites as w
            on a.account_id = w.account_id

        left join employees as e
            on a.account_id = e.account_id

        left join country as c
            on a.account_id = c.account_id

        left join access_chains as ac
            on a.account_id = ac.account_id

        left join firmographics as f
            on a.account_id = f.account_id

        left join users as ao
            on a.account_owner_id = ao.user_id

        left join users as csm
            on a.csm_id = csm.user_id
)

select * from final
