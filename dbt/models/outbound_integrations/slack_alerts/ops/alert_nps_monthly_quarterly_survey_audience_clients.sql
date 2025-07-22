-- alert_nps_monthly_quarterly_survey_audience_clients.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts']
) }}

with dim_organization as (
    select
        pocs.organization_id,
        dim.name as organization_name,
        dim.billing_country_code as organization_country,
        pro2.first_name as first_name,
        pro2.last_name as last_name,
        pocs.poc_email,
        coalesce(pocs.profile_id, pro.profile_id) as poc_profile_id,
        coalesce(pocs.poc_country_code, pro.citizen_country, pro2.country) as poc_country,

        --pocs.poc_level,
        --pocs.poc_region,
        pro2.current_onboarding_step_date as email_onboarded_at,
        org.current_onboarding_status,
        org.current_onboarding_status_updated_at,
        listagg(pocs.poc_type, ',') as poc_type
    from
        {{ ref('dim_organization') }} as dim
        left join {{ ref('stg_deel_public__organizations') }} as org
            on dim.organization_id = org.organization_id
        left join {{ ref('stg_deel_public__organization_main_pocs') }} as pocs
            on dim.organization_id = pocs.organization_id
        left join {{ ref('dim_profile') }} as pro
            on pocs.poc_email = pro.email and pro.profile_type = 'client'
        left join {{ ref('stg_deel_public__profile') }} as pro2
            on pocs.poc_email = pro2.email and pro2.profile_type = 'client'

    where
        (dim.total_contracts_ever > 0 or dim.account_id is not null) -- in BI show only organizations with at least 1 contract or SF account
        and dim.count_total_contracts_active > 0
        and dim.is_churn = false
        and org.current_onboarding_status = 'COMPLETED'
        and pro2.current_onboarding_step ilike '%completed%'
        and dim.is_whitelabel_enabled = false
    group by all
),

base as (

    select
        dim_organization.first_name,
        dim_organization.last_name,
        dim_organization.poc_email as email,
        dim_organization.organization_name as company,
        dim_organization.poc_profile_id as client_poc_profile_id,
        dim_organization.poc_type as client_poc_type,
        dim_organization.poc_country as client_poc_country,
        --dim_organization."POC_LEVEL"  AS "client.poc_level",
        dim_organization.organization_id as client_organization_id,
        dim_organization.organization_country as client_organization_country,
        datediff(
            month,
            date_trunc('month', dim_organization.email_onboarded_at),
            date_trunc('month', current_timestamp)
        ) as months_since_active_for_nps
    from
        dim_organization
    where dim_organization.organization_id != '3536'
    group by
        --(to_date(dim_organization.current_onboarding_status_updated_at)),
        1,
        2,
        3,
        4,
        5,
        6,
        7,
        8,
        9,
        10
    order by
        1
)

select
    first_name,
    last_name,
    email,
    company,
    client_poc_profile_id,
    client_poc_type,
    client_poc_country,
    client_organization_id,
    client_organization_country,
    months_since_active_for_nps,
    date_trunc('month', current_timestamp)::date as current_month_of_survey_sendout
from base
where months_since_active_for_nps % 3 = 0 and months_since_active_for_nps != 0
order by months_since_active_for_nps asc, client_organization_id asc -- noqa: AM06
