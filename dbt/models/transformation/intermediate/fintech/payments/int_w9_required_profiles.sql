-- int_w9_required_profiles.sql

{{
  config(
    materialized = 'table',
    unique_key = 'profile_id',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with contracts as (
    select
        contract_id,
        contractor_profile_id,
        client_legal_entity_id
    from {{ ref('stg_deel_public__contract') }}
),

invoices as (
    select
        contract_id,
        status
    from {{ ref('int_child_invoices') }}

    union all

    select
        contract_id,
        status
    from {{ ref('int_credit_notes') }}
),

paid_invoices as (
    select contract_id
    from invoices
    where status = 'paid'
),

w9_tax_forms as (
    select
        contractor_id,
        tax_form_type
    from {{ ref('stg_deel_public__tax_forms') }}
    where tax_form_type = 'W9'
),

us_legal_entities as (
    select legal_entity_id
    from {{ ref('stg_deel_public__legal_entities') }}
    where country_code = 'US'
),

w9_eligible_profiles as (
    select
        profile_id,

        first_name,
        name,
        email,
        city,
        profile_type,
        timezone,
        company_type,
        company_country,
        country,
        tax_residence_country,
        company_personal_citizen,
        kyc,

        is_eor,
        is_employee,
        has_company,

        last_login
    from {{ ref('stg_deel_public__profile') }}
    where
        -- Condition 1. - User is a contractor
        profile_type = 'contractor'
        -- Condition 2. - User is US tax resident OR a US company (e.g. contractor hires another contractor in Deel)
        and
        (
            (company_type = 'individual' and (tax_residence_country = 'US' or company_personal_citizen = 'US'))
            or
            (company_type = 'company' and company_country = 'US')
        )
        -- Condition 3. - User is not an EOR
        and is_eor = false
        -- Condition 4. - User is not an employee
        and is_employee = false
),

final as (
    select distinct
        -- IDs
        c.contract_id,
        c.contractor_profile_id,
        c.client_legal_entity_id,
        ule.legal_entity_id,

        -- Strings
        w9ep.first_name,
        w9ep.name,
        w9ep.email,
        w9ep.city,
        w9ep.profile_type,
        w9ep.timezone,
        w9ep.company_type,
        w9ep.company_country,
        w9ep.country as country_code_iso2,
        w9ep.tax_residence_country as company_personal_tax_residence,
        w9ep.company_personal_citizen,
        w9ep.kyc as current_kyc,

        -- Numerics

        -- Booleans
        w9ep.is_eor,
        w9ep.is_employee,
        w9ep.has_company,
        coalesce((w9tf.tax_form_type = 'W9'), false) as has_w9_tax_form_uploaded,

        -- Dates

        -- Timestamps
        w9ep.last_login as last_login_time
        -- Semi-structured data
    from w9_eligible_profiles as w9ep
        inner join contracts as c
            on w9ep.profile_id = c.contractor_profile_id
        inner join paid_invoices as pi
            on c.contract_id = pi.contract_id
        -- Filter for only legal entities with US address
        inner join us_legal_entities as ule
            on c.client_legal_entity_id = ule.legal_entity_id
        left join w9_tax_forms as w9tf
            on w9ep.profile_id = w9tf.contractor_id
)

select *
from final
