-- int_client_intelligence_account.sql

{{ config(
    materialized = 'table',
    schema = 'core',
    tags = ['salesforce'],
) }}

with accounts as (
    select * from {{ ref('stg_salesforce_deel__accounts') }}
),

account_team_members as (
    select * from {{ ref('stg_salesforce_deel__account_team_members') }}
),

accounts_enriched as (
    select * from {{ ref('int_account_enriched') }}
),

activities as (
    select * from {{ ref('int_salesforce_activities') }}
),

users as (
    select * from {{ ref('int_salesforce_users') }}
),


golden_deel as (
    select *
    from {{ ref('int_organization_golden_deel_monthly') }}
    where reporting_month = (select max(a.reporting_month) from {{ ref('int_organization_golden_deel_monthly') }} as a)
),

last_activities as (
    select
        a.account_id,
        max_by(case when u.sales_role = 'GWC SDR' then a.activity_id end, a.activity_date) as last_activity_id_gwc_sdr,
        max_by(case when u.sales_role = 'AE' then a.activity_id end, a.activity_date) as last_activity_id_ae,
        max_by(case when u.sales_role = 'GWC' then a.activity_id end, a.activity_date) as last_activity_id_gwc,
        max_by(case when u.sales_role = 'SDR' then a.activity_id end, a.activity_date) as last_activity_id_sdr
    from activities as a
        left join users as u
            on a.activity_owner_id = u.user_id
    where
        a.activity_type is not null
        and a.activity_type != 'Other'
    group by 1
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

int_csm_segment as (
    select
        account_id,
        csm_segment
    from {{ ref('int_csm_segment') }}
),

revenue as (
    select * from {{ ref('fact_revenues_base') }}
),

revenue_streams as (
    select * from {{ ref('stg_deel_revenue__revenue_streams') }}
),

-- Extract dates where each account had revenue
account_last_revenue_date as (
    select
        r.account_id,
        max(r.revenue_date) as last_saas_revenue_date
    from revenue as r
        inner join revenue_streams as rs
            on r.revenue_stream_id = rs.revenue_stream_id
    where rs.is_saas
    group by 1
),

final as (
    select
        -- IDs
        a.account_id,
        a.organization_id,
        a.account_owner_id,
        a.csm_id,
        a.account_main_poc_contact_id,
        a.bdr_account_owner_id,
        la.last_activity_id_gwc_sdr,
        la.last_activity_id_ae,
        la.last_activity_id_gwc,
        la.last_activity_id_sdr,

        -- Strings
        a.account_name,
        ae.industry_enriched as account_industry,
        ae.region_enriched,
        ae.sub_region_enriched,
        ae.hq_country_iso_2_enriched,
        ae.hq_country_name_enriched,
        ae.segment_enriched,
        ae.sub_segment_enriched,
        ae.hq_country_iso_2_enriched_source,
        ae.hq_country_iso_2_enriched_sources_list,
        ae.num_employees_enriched_source,
        ae.num_employees_sources_list,
        ac.account_access_email_chain,
        ics.csm_segment,
        case
            when alrd.account_id is null then 'prospect'
            when alrd.last_saas_revenue_date >= current_date - interval '180 days' then 'customer'
            else 'churned'
        end as account_type,

        -- Numerics
        ae.num_employees_enriched,
        coalesce(gd.golden_deel_points, 0) as golden_deel_points,

        -- Booleans
        coalesce(gd.is_organization_golden, false) as is_organization_golden,
        alrd.last_saas_revenue_date

    from
        accounts as a
        left join accounts_enriched as ae
            on a.account_id = ae.account_id
        left join last_activities as la
            on a.account_id = la.account_id
        left join golden_deel as gd
            on a.organization_id = gd.organization_id
        left join access_chains as ac
            on a.account_id = ac.account_id
        left join int_csm_segment as ics
            on a.account_id = ics.account_id
        left join account_last_revenue_date as alrd
            on a.account_id = alrd.account_id

)

select * from final
