-- gsc_th_provident_fund_application_form.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'zapier',
    tags = ['daily']
) }}

with dim_eor_contracts as (

    select *
    from {{ ref('dim_eor_contracts') }}

),

dim_contracts as (

    select *
    from {{ ref('dim_contracts') }}

),

dim_profile as (

    select *
    from {{ ref('dim_profile') }}

),

dim_country as (

    select *
    from {{ ref('dim_country') }}

),

fact_payslips as (

    select *
    from {{ ref('fact_payslips') }}

),

contract_personal_information as (

    select *
    from {{ ref('contract_personal_information') }}

),

fact_eor_compliance_documents as (

    select *
    from {{ ref('fact_eor_compliance_documents') }}

),

final as (

    select
        -- Primary Key
        {{ dbt_utils.generate_surrogate_key(['eor.contract_oid', 'ecd.title']) }} as gsc_th_provident_fund_application_form_id,

        -- IDs
        eor.contract_oid,

        -- Strings
        c.admin_dash_link,
        case
            when eor.organization_id = '3536' then sha2(eor.worker_name, 224)
            else eor.worker_name
        end as employee_legal_name,
        ecd.title,
        co.name as country,
        pr.email as contractor_email,
        c.status,
        eor.eor_type,

        -- Booleans
        ecd.is_delivered,

        -- Timestamps
        cpi.employment_start_date,
        ecd.file_updated_at,
        ecd.file_approved_at,

        -- Numerics
        count(ps.payslip_id) as payslips_count

    from dim_eor_contracts as eor
        left join dim_contracts as c
            on eor.contract_id = c.contract_id
        left join dim_profile as pr
            on eor.worker_profile_id = pr.profile_id
        left join dim_country as co
            on eor.eor_country_code = co.alpha_2
        left join fact_payslips as ps
            on eor.eor_contract_id = ps.eor_contract_id
        left join contract_personal_information as cpi
            on eor.contract_id = cpi.contract_id
        left join fact_eor_compliance_documents as ecd
            on eor.eor_contract_id = ecd.eor_contract_id
    where
        (eor.is_internal is null or eor.is_internal = false)
        and (eor.is_duplicate is null or eor.is_duplicate = false)
        and (eor.is_probable_fake_quote is null or eor.is_probable_fake_quote = false)
        and c.status in ('in_progress', 'processing_payment')
        and co.name = 'Thailand'
        and ecd.title = 'Provident Fund Membership Application'
    group by all

)

select *
from final
