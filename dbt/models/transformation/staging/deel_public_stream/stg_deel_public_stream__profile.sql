-- stg_deel_public_stream__profile

{{
  config(
    materialized = 'view',
    schema = 'deel_public_stream',
    tags = ['ddd_source', 'estuary_staging']
  )
}}

{%- set private_domains = "('gmail', 'letsdeel', 'yahoo', 'aol', 'googlemail', 'protonmail', 'proton',
            'outlook', 'hotmail', 'msn', 'live', 'mail', 'heymail', 'qq', 'icloud', 'me', 'yandex', 't-online', 'gmx',
            'fastmail', 'inbox', 'bk', 'rambler', 'seznam', 'freemail', 'mailfence', 'hushmail')" -%}

with final as (
    select

        id as profile_id,
        public_id as profile_uuid,
        user_id,
        icp_id,
        employee_external_id,
        personal_team as team_id,
        last_team as last_team_id,
        last_organization_id,
        company_id,
        address_id,
        stripe_customer_id,
        stripe_gb_customer_id,

        -- Strings
        coalesce(first_name, company['personal']['firstName']::varchar) as first_name,
        middle_name,
        coalesce(last_name, company['personal']['lastName']::varchar) as last_name,

        -- Name generation logic
        case
            when nullif(last_name, '') is null
                then
                    case
                        when nullif(middle_name, '') is null then first_name
                        else first_name || ' ' || middle_name
                    end
            when nullif(first_name, '') is null
                then
                    case
                        when nullif(last_name, '') is null then middle_name
                        else middle_name || ' ' || last_name
                    end
            when nullif(middle_name, '') is null
                then
                    case
                        when nullif(first_name, '') is null then last_name
                        else first_name || ' ' || last_name
                    end
            else first_name || ' ' || middle_name || ' ' || last_name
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
        current_onboarding_step,
        compliance_review as first_time_invoice_review_status,
        country,
        lower(kyc) as kyc,

        -- Age calculation
        case
            when date_trunc('year', dob) >= '1900-01-01' and date_trunc('year', dob) <= date_trunc('year', current_date)
                then date_part('year', current_date) - date_part('year', dob)
        end as age,

        -- Age bracket
        case
            when age between 16 and 24 then '16 - 24'
            when age between 25 and 34 then '25 - 34'
            when age between 35 and 44 then '35 - 44'
            when age between 45 and 54 then '45 - 54'
            when age between 55 and 64 then '55 - 64'
            when age between 65 and 80 then '65 - 80'
        end as age_bracket,

        -- Age bracket by year
        case
            when age >= 16 and date_part('year', dob) >= 2000 then 'Post 00s'
            when date_part('year', dob) >= 1990 then 'Post 90s'
            when date_part('year', dob) >= 1980 then 'Post 80s'
            when date_part('year', dob) >= 1970 then 'Post 70s'
            when date_part('year', dob) >= 1900 and date_part('year', dob) < 1970 then 'Pre 70s'
        end as age_bracket_year,

        -- Numerics
        deel_fee_percent,

        -- Booleans
        is_eor,
        is_auto_withdraw_enabled,
        is_auto_pay_enabled,
        is_own_shareholder,
        auto_approve_withdrawal as has_auto_approve_withdrawal,
        employee as is_employee,
        coalesce(dashboard['isPeopleListEnabled']::boolean, false) as is_hris_beta_flag,
        coalesce(has_accepted_get_hired_program, false) as has_accepted_get_hired_program,

        -- Dates
        current_onboarding_step_date,
        dob as birth_date,

        -- Timestamps
        last_login,
        created_at,
        updated_at,
        archived_at

    from {{ source('deel_public_stream', 'profile_live') }}
    where "_meta/op" != 'd'
)

select *
from final
