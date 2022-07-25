{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["postgres_rds_dimensions", "hourly", "transform"]
) }}

{%- set private_domains = "('gmail', 'letsdeel', 'yahoo', 'aol', 'googlemail', 'protonmail',
            'outlook', 'hotmail', 'mail', 'heymail', 'qq')" -%}

-- CLIENTS

with deduping_team_profile as (
    select
        tps.profile_id,
        tps.team_id,
        ts.owner_id
    from
        {{ active_snapshot('team_profile_snapshot') }} tps
        left join {{ active_snapshot('teams_snapshot') }} ts
            on tps.team_id = ts.team_id
    qualify row_number() over (partition by tps.profile_id order by tps._fivetran_synced asc) = 1
),

deduping_organization_profile as (
    select
        ops.profile_id,
        ops.organization_id,
        os.creator_profile_id
    from
        {{ active_snapshot('organization_profile_snapshot') }} ops
        left join {{ active_snapshot('organizations_snapshot') }} os
            on ops.organization_id = os.organization_id
    qualify row_number() over (partition by ops.profile_id order by ops._fivetran_synced asc) = 1
),

last_client_org as (
    select distinct
        tps.profile_id,
        first_value(ts.organization_id) over(partition by tps.profile_id order by ts.created_at desc) as last_organization_id
    from {{ active_snapshot('team_profile_snapshot') }} tps
        join {{ active_snapshot('teams_snapshot') }} ts
            on ts.team_id = tps.team_id
),

last_org_per_profile_invoice as (
    select distinct
        iff(inv.contractor_profile_id > 0, inv.contractor_profile_id, inv.client_profile_id) as profile_id,
        first_value(inv.organization_id) over(partition by profile_id order by inv.paid_at desc) as last_organization_id
    from {{ ref('fact_invoices') }} inv
    where
        inv.paid_at is not null
),

opportunity_domains as (
    select distinct split_part(split_part(c.contact_email, '@', 2), '.', 1) as opp_domain
    from
        {{ ref('active_salesforce_opportunities') }} o
        join {{ ref('active_salesforce_contacts') }} c
            on o.account_id = c.account_id
),

first_profile_with_domain as (
    select
        split_part(split_part(ps.email, '@', 2), '.', 1) as domain,
        ps.profile_id,
        ps.created_at
    from {{ active_snapshot('profile_snapshot') }} ps
    qualify row_number() over (partition by domain order by created_at asc) = 1
),

clean_sf_contact_info as (
    select distinct
        ssc.contact_email,
        first_value(ssc.contact_id) over(partition by ssc.contact_email order by ssc.created_date desc) as last_sf_contact_id
    from {{ ref('active_salesforce_contacts') }} ssc
    where
        ssc.contact_email is not null
        and ssc.contact_id is not null
),

churn_input as (
    select
        client_profile_id as profile_id,
        max(paid_at) as last_paid_invoice
    from {{ ref('base_invoices') }}
    where
        status = 'paid'
        and paid_at is not null
    group by 1
),

-- CONTRACTORS

contractor_advances as (
    select
        profile_id,
        count(*) as total_advances
    from {{ active_snapshot('advances_snapshot') }}
    where approved_at is not null
    group by 1
),

contractor_withdrawal_method as (
    select
        wms.profile_id,
        first_value(wms.payment_method) over(partition by wms.profile_id order by wms.created_at desc) as preferred_withdrawal_method,
        first_value(wms.payload['currency']) over(partition by wms.profile_id order by wms.created_at desc) as preferred_withdrawal_currency
    from {{ active_snapshot('withdraw_method_snapshot') }} as wms
    where wms.is_default = true
),

contractor_files_count as (
    select
        cf.profile_id,
        count(*) as total_contractor_uploaded_files
    from {{ active_snapshot('contractor_files_snapshot') }} as cf
    group by 1
)

select
    ps.profile_id,
    ps.user_id,
    ps.team_id,
    ps.profile_type,
    ps.is_employee,
    ps.created_at,
    ps.email,
    split_part(split_part(ps.email, '@', 2), '.', 1) as domain,
    iff(domain in {{ private_domains }}, 'private_domain', 'professional_domain') as domain_type,
    iff(ps.name = 'Deel', ps.name || ' ' || ps.country, ps.name) as name,
    ps.country as country,
    ps.kyc,
    ps.job_title,
    ps.is_compliance_review_confirmed,
    case
        when ps.profile_id = 270222 then 9644 -- ciklum -- TODO to be removed after shield release + comp. strucutre review https://letsdeel.atlassian.net/browse/DR-1864
        when ps.profile_id = 100996 then 3884 -- bitpanda
        when ps.profile_id = 146894 then 33070 -- atelusinternational
        else coalesce(ps.last_organization_id, lco.last_organization_id, lop.last_organization_id)
    end as last_organization_id,
    coalesce(ps.company_data['personal']['firstName']::varchar, split_part(ps.name, ' ', 1)) as first_name,
    coalesce(ps.company_data['personal']['lastName']::varchar, split_part(ps.name, ' ', -1)) as last_name,
    ps.dob as birth_date,
    case
        when date_trunc('year', birth_date) >= '1900-01-01'
            and date_trunc('year', birth_date) <= date_trunc('year', current_date::date)
            then date_part('year', current_date) - date_part('year', birth_date)
    end as age,
    case
        when age between 16 and 24 then '16 - 24'
        when age between 25 and 34 then '25 - 34'
        when age between 35 and 44 then '35 - 44'
        when age between 45 and 54 then '45 - 54'
        when age between 55 and 64 then '55 - 64'
        when age between 65 and 80 then '65 - 80'
    end as age_bracket,
    case
        when age >= 16 and date_part('year', birth_date) >= 2000 then 'Post 00s'
        when date_part('year', birth_date) >= 1990 then 'Post 90s'
        when date_part('year', birth_date) >= 1980 then 'Post 80s'
        when date_part('year', birth_date) >= 1970 then 'Post 70s'
        when date_part('year', birth_date) >= 1900 and date_part('year', birth_date) < 1970 then 'Pre 70s'
    end as age_bracket_year,
    ps.company_data['personal']['country']::varchar as residential_country,
    ps.company_data['personal']['taxResidence']::varchar as tax_residence_country,
    coalesce(ps.company_data['personal']['province']::varchar, ps.company_data['province']::varchar, ps.company_data['state']::varchar, ps.company_data['personal']['state']::varchar, 'Unknown') as residential_province,
    coalesce(ps.company_data['personal']['city']::varchar, ps.company_data['city']::varchar, ps.company_data['entityType']['city']::varchar, ps.company_data['registration']['city']::varchar, ps.company_data['invoice']['city']::varchar, 'Unknown') as city,
    ps.company_data['personal']['street']::varchar as street,
    ps.company_data['personal']['zip']::varchar as zip,
    case
        when ps.company_data['phone']['number'] is not null then concat(ps.company_data['phone']['code']::varchar, ps.company_data['phone']['number']::varchar)
        else ps.company_data['phone']::varchar
    end as phone_number,
    ps.company_data['legalCompanyName']::varchar as legal_company_name,
    -- Clients
    case
        when ci.last_paid_invoice is null then null
        when date_trunc('month', ci.last_paid_invoice) < date_trunc('month', current_timestamp() - interval '2 months') then true
        else false
    end as is_churn,
    ci.last_paid_invoice,
    csci.last_sf_contact_id,
    case
        when dtp.owner_id is null then 'no_team'
        when dtp.owner_id = ps.profile_id then 'team_owner'
        else 'team_member'
    end as team_status,
    case
        when dop.creator_profile_id is null then 'no_org'
        when dop.creator_profile_id = ps.profile_id then 'org_owner'
        else 'org_member'
    end as org_status,
    ps.last_login,
    iff(od.opp_domain is null, false, true) as is_opportunity_with_that_domain,
    iff(fpwd.profile_id is not null, true, false) as is_first_profile_with_domain,
    iff(domain_type = 'professional_domain' and
        team_status in ('no_team', 'team_owner') and
        org_status in ('no_org', 'org_owner') and
        is_opportunity_with_that_domain = false and
        is_first_profile_with_domain = true, true, false) as is_self_signup,
    -- Contractors
    cu.card_user_id,
    case
        when cu.contractor_id is not null then 1
        else 0
    end as is_deel_card_user,
    cu.created_at as got_deel_card_at,
    cadv.total_advances,
    case 
        when cadv.total_advances = 1 then 'one-time'
        when cadv.total_advances > 1 then 'repeat'
        else 'no advances'
    end as advance_user_type,
    cwm.preferred_withdrawal_method,
    cwm.preferred_withdrawal_currency::varchar as preferred_withdrawal_currency,
    cf.total_contractor_uploaded_files,
    case
        when fri.invitee_profile_id is not null then 'referral'
        when du.email is not null then 'firstbase'
    end as user_source_type
from
    {{ active_snapshot('profile_snapshot') }} ps
    -- Clients
    left join deduping_team_profile dtp
        on ps.profile_id = dtp.profile_id
    left join deduping_organization_profile dop
        on ps.profile_id = dop.profile_id
    left join opportunity_domains od
        on split_part(split_part(ps.email, '@', 2), '.', 1) = od.opp_domain
    left join first_profile_with_domain fpwd
        on ps.profile_id = fpwd.profile_id
    left join last_client_org lco
        on lco.profile_id = ps.profile_id
    left join last_org_per_profile_invoice lop
        on lop.profile_id = ps.profile_id
    left join clean_sf_contact_info csci
        on csci.contact_email = ps.email
    left join churn_input ci
        on ci.profile_id = ps.profile_id
    left join {{ ref('fact_referral_invitations') }} fri
        on fri.invitee_profile_id = ps.profile_id
    left join {{ ref('dim_user') }} du
        on du.email = ps.email and du.source = 'firstbase'
    -- Contractors
    left join {{ active_snapshot('card_user_snapshot') }} as cu
        on cu.contractor_id = ps.profile_id
    left join contractor_advances as cadv
        on cadv.profile_id = ps.profile_id
    left join contractor_withdrawal_method as cwm
        on cwm.profile_id = ps.profile_id
    left join contractor_files_count as cf
        on cf.profile_id = ps.profile_id