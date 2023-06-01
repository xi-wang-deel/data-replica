{{ config(
    materialized = "table",
    schema = "base",
    tags = ["hourly"],
    unique_key = "profile_id",
) }}

{%- set private_domains = "('gmail', 'letsdeel', 'yahoo', 'aol', 'googlemail', 'protonmail',
            'outlook', 'hotmail', 'mail', 'heymail', 'qq')" -%}

-- Description:
-- Base table for pulling fields from the profile snapshot.

select
    profile_id,
    user_id,
    team_id,
    profile_type,
    is_employee,
    created_at,
    email,
    split_part(split_part(email, '@', 2), '.', 1) as domain,
    iff(domain in {{ private_domains }}, 'private_domain', 'professional_domain') as domain_type,
    iff(name = 'Deel', name || ' ' || country, name) as name,
    country as country,
    kyc,
    job_title,
    is_compliance_review_confirmed,
    first_time_invoice_review_status,
    last_organization_id,
    timezone,
    address_id,
    has_auto_approve_withdrawal,
    citizen_country,
    data,
    company_data,
    object_keys(data['POWExpirationDate']) [0] as pow_requirement_id,
    data['POWExpirationDate'][object_keys(data['POWExpirationDate']) [0]]::datetime as pow_expiration_date,
    coalesce(first_name, company_data['personal']['firstName']::varchar, split_part(name, ' ', 1)) as first_name,
    middle_name,
    coalesce(last_name, company_data['personal']['lastName']::varchar, split_part(name, ' ', -1)) as last_name,
    username,
    dob as birth_date,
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
    company_data['personal']['country']::varchar as residential_country,
    company_data['personal']['taxResidence']::varchar as tax_residence_country,
    coalesce(company_data['personal']['province']::varchar, company_data['province']::varchar, company_data['state']::varchar, company_data['personal']['state']::varchar, 'Unknown') as residential_province,
    coalesce(company_data['personal']['city']::varchar, company_data['city']::varchar, company_data['entityType']['city']::varchar, company_data['registration']['city']::varchar, company_data['invoice']['city']::varchar, 'Unknown') as city,
    company_data['personal']['street']::varchar as street,
    company_data['personal']['zip']::varchar as zip,
    case
        when company_data['phone']['number'] is not null then concat(company_data['phone']['code']::varchar, company_data['phone']['number']::varchar)
        else company_data['phone']::varchar
    end as phone_number,
    company_data['legalCompanyName']::varchar as legal_company_name,
    company_data['country']::varchar as company_country,
    company_data['province']::varchar as company_province,
    company_data['city']::varchar as company_city,
    company_data['zip']::varchar as company_zip,
    company_data['street']::varchar as company_street,
    company_data['timezone']::varchar as company_timezone,
    company_data['type']::varchar as company_type,
    company_data['invoice']['taxId']::varchar as company_tax_id,
    company_data['personal']['citizen']::varchar as company_personal_citizen,
    company_data['personal']['idType']::varchar as company_personal_id_type,
    company_data['personal']['personalId']::varchar as company_personal_id,
    ifnull(dashboard['isPeopleListEnabled']::boolean, false) as is_hris_beta_flag,
    last_login,
    archived_at,
    signature
from
    {{ active_snapshot('profile_snapshot') }}
where
    {{ filter_out_test_profile_id('profile_id') }}
    and {{ filter_out_test_team_id('team_id') }}