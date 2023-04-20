{{
  config(
    materialized = 'table',
    unique_key = 'profile_id',
    schema = 'payments',
    tags = ['hourly']
  )
}}

with profiles as (
    select *
    from {{ ref('stg_deel_public__profile') }}
    where true
        -- Not deleted
        and _fivetran_deleted = false
),

contracts as (
    select
        contract_id,
        contractor_profile_id,
        client_legal_entity_id
    from {{ ref('stg_public__contract') }}
),

paid_invoices as (
    select
        contract_id,
        paid_at
    from {{ ref('base_invoices') }}
    where true
        and status = 'paid'
),

w9_tax_forms as (
    select
        contractor_id,
        tax_form_type
    from {{ active_snapshot('tax_forms_snapshot') }}
    where true
        and tax_form_type = 'W9'
),

legal_entities as (
    select
        legal_entity_id,
        country_code
    from {{ active_snapshot('legal_entities_snapshot') }}
),

us_legal_entities as (
    select legal_entity_id
    from legal_entities
    where true
        and country_code = 'US'
),

w9_eligible_profiles as (
    select *
    from profiles
    where true
        -- Condition 1. - User is a contractor
        and profile_type = 'contractor'
        -- Condition 2. - User is US tax resident OR a US company (e.g. contractor hires another contractor in Deel)
        and
            (
                (company_type = 'individual' and (company_personal_tax_residence = 'US' or company_personal_citizen = 'US'))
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
        c.contractor_profile_id,
        c.contract_id,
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
        w9ep.country_code_iso2,
        w9ep.company_personal_tax_residence,
        w9ep.company_personal_citizen,
        w9ep.current_kyc,

        -- Numerics

        -- Booleans
        w9ep.is_eor,
        w9ep.is_employee,
        w9ep.has_company,
        coalesce((w9tf.tax_form_type = 'W9'), false) as has_w9_tax_form_uploaded,

        -- Dates
        -- Timestamps
        w9ep.last_login_time
        -- Semi-structured data
    from w9_eligible_profiles as w9ep
        join contracts as c
            on c.contractor_profile_id = w9ep.profile_id
        join paid_invoices as pi
            on pi.contract_id = c.contract_id
        -- Filter for only legal entities with US address
        join us_legal_entities as ule
            on c.client_legal_entity_id = ule.legal_entity_id
        left join w9_tax_forms as w9tf
            on w9ep.profile_id = w9tf.contractor_id
)

select *
from final
