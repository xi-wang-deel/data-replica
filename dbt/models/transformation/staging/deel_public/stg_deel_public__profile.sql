-- stg_deel_public__profile

{{
  config(
    materialized = 'table',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

{%- set private_domains = "('gmail', 'letsdeel', 'yahoo', 'aol', 'googlemail', 'protonmail', 'proton',
            'outlook', 'hotmail', 'msn', 'live', 'mail', 'heymail', 'qq', 'icloud', 'me', 'yandex', 't-online', 'gmx',
            'fastmail', 'inbox', 'bk', 'rambler', 'seznam', 'freemail', 'mailfence', 'hushmail')" -%}

with final as (
    select
        -- IDs
        id as profile_id,
        public_id as profile_uuid,
        user_id,
        icp_id,
        employee_external_id,
        personal_team as team_id,
        last_team as last_team_id,
        current_legal_entity_id,
        last_organization_id,
        company_id,
        address_id,
        stripe_customer_id,
        stripe_gb_customer_id,
        object_keys(data['POWExpirationDate'])[0] as pow_requirement_id,

        -- Strings
        coalesce(first_name, company['personal']['firstName']::varchar, split_part(name, ' ', 1)) as first_name,
        middle_name,
        coalesce(last_name, company['personal']['lastName']::varchar, split_part(name, ' ', -1)) as last_name,

        -- Generate column which is not tracked through fivetran, Data Team needs to maintain this logic to align with postgres deel_public.profiles.
        case
            when (nullif(last_name, ''::text) is null)
                then
                    case
                        when (nullif(middle_name, ''::text) is null) then first_name
                        else ((first_name || ' '::text) || middle_name)
                    end
            when (nullif(first_name, ''::text) is null)
                then
                    case
                        when (nullif(last_name, ''::text) is null) then middle_name
                        else ((middle_name || ' '::text) || last_name)
                    end
            when (nullif(middle_name, ''::text) is null)
                then
                    case
                        when (nullif(first_name, ''::text) is null) then last_name
                        else ((first_name || ' '::text) || last_name)
                    end
            else ((((first_name || ' '::text) || middle_name) || ' '::text) || last_name)
        end as name_generated,

        iff(name_generated = 'Deel', name_generated || ' ' || country, name_generated) as name,
        email,
        split_part(split_part(email, '@', 2), '.', 1) as domain,
        iff(domain in {{ private_domains }}, 'private_domain', 'professional_domain') as domain_type,
        profile_type,
        case
            when profile_type in ('client', 'client_temporary') then 'client'
            when profile_type in ('contractor', 'direct_employee', 'hris_direct_employee', 'peo_employee') or employee = true then 'worker'
            when profile_type is null then null
            else 'other'
        end as profile_category,
        pic_url,
        case
            when company['phone']['number'] is not null then concat(company['phone']['code']::varchar, company['phone']['number']::varchar)
            else company['phone']::varchar
        end as phone_number,
        job_title,
        username,
        signature,
        timezone,
        currency,
        nullif(citizen, '') as citizen_country,
        flags,
        signature_url,
        invitation_message,
        advance_approval_type,
        current_onboarding_step,
        compliance_review as first_time_invoice_review_status,
        country,
        lower(kyc) as kyc,
        case
            when
                date_trunc('year', dob) >= '1900-01-01' and date_trunc('year', dob) <= date_trunc('year', current_date::date)
                then date_part('year', current_date) - date_part('year', dob)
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
            when age >= 16 and date_part('year', dob) >= 2000 then 'Post 00s'
            when date_part('year', dob) >= 1990 then 'Post 90s'
            when date_part('year', dob) >= 1980 then 'Post 80s'
            when date_part('year', dob) >= 1970 then 'Post 70s'
            when date_part('year', dob) >= 1900 and date_part('year', dob) < 1970 then 'Pre 70s'
        end as age_bracket_year,
        company['personal']['country']::varchar as residential_country,
        company['personal']['taxResidence']::varchar as tax_residence_country,
        company['invoice']['country']::varchar as invoicing_country,
        coalesce(
            company['personal']['province']::varchar,
            company['province']::varchar,
            company['state']::varchar,
            company['personal']['state']::varchar,
            'Unknown'
        ) as residential_province,
        coalesce(
            company['personal']['city']::varchar,
            company['city']::varchar,
            company['entityType']['city']::varchar,
            company['registration']['city']::varchar,
            company['invoice']['city']::varchar,
            'Unknown'
        ) as city,
        company['personal']['street']::varchar as street,
        company['personal']['zip']::varchar as zip,
        company['legalCompanyName']::varchar as legal_company_name,
        company['country']::varchar as company_country,
        company['province']::varchar as company_province,
        company['city']::varchar as company_city,
        company['zip']::varchar as company_zip,
        company['street']::varchar as company_street,
        company['timezone']::varchar as company_timezone,
        company['type']::varchar as company_type,
        company['invoice']['taxId']::varchar as company_tax_id,
        company['personal']['citizen']::varchar as company_personal_citizen,
        company['personal']['idType']::varchar as company_personal_id_type,
        company['personal']['personalId']::varchar as company_personal_id,

        -- Numerics
        deel_fee_percent,

        -- Booleans
        is_eor,
        is_auto_withdraw_enabled,
        is_auto_pay_enabled,
        is_own_shareholder,
        auto_approve_withdrawal as has_auto_approve_withdrawal,
        compliance_review_confirmed as is_compliance_review_confirmed,
        employee as is_employee,
        company is not null as has_company,
        coalesce(dashboard['isPeopleListEnabled']::boolean, false) as is_hris_beta_flag,
        _fivetran_deleted,
        coalesce(has_accepted_get_hired_program, false) as has_accepted_get_hired_program,

        -- Dates
        current_onboarding_step_date,
        dob as birth_date,
        data['POWExpirationDate'][object_keys(data['POWExpirationDate'])[0]]::datetime as pow_expiration_date,

        -- Timestamps
        last_login,
        created_at,
        updated_at,
        archived_at,
        _fivetran_synced,

        -- Semi-structured data
        dashboard,
        company as company_data,
        data

    from {{ source('deel_public', 'profile') }}
)

select *
from final
where
    _fivetran_deleted = false
    and {{ filter_out_test_profile_id('profile_id') }}
    and {{ filter_out_test_team_id('team_id') }}
