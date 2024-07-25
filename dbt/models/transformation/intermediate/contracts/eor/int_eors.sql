-- int_eors.sql

{{ config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly', 'eor']
) }}

with eor_profile_info as (
    select
        eor.eor_id,
        iff(p.name = 'Deel', p.name || ' ' || p.country, p.name) as eor_name,
        p.email as eor_email,
        coalesce(p.legal_company_name, le.name) as eor_legal_name,
        coalesce(p.company_province, le.province) as eor_state,
        coalesce(p.company_city, le.city) as eor_city,
        p.company_street as eor_address,
        p.company_zip as eor_zip,
        coalesce(p.signature, tx.signer) as signer_name_on_sow_and_ea,
        icp.name as icp_name,
        le.phone as legal_entity_phone_number,
        le.registration_number as legal_entity_registration_number,
        le.vat_id as legal_entity_vat_id,
        ble.name as billing_legal_entity_name
    from
        {{ ref('stg_deel_public_eor__eors') }} as eor
        left join {{ ref('stg_deel_public__profile') }} as p
            on eor.profile_id = p.profile_id
        left join {{ ref('stg_deel_public__eor_tax_data') }} as tx
            on eor.eor_taxdata_id = tx.eor_tax_data_id
        left join {{ ref('stg_deel_public__icps') }} as icp
            on eor.icp_id = icp.icp_id
        left join {{ ref('stg_deel_public__legal_entities') }} as le
            on eor.legal_entity_id = le.legal_entity_id
        left join {{ ref('stg_deel_public__legal_entities') }} as ble
            on eor.billing_legal_entity_id = ble.legal_entity_id
),

additional_info as (
    select
        eor.legal_entity_id,
        le.name as eor_legal_entity_name,
        array_agg(p.name) as core_ops_country_owner_name,
        array_agg(p.email) as core_ops_country_owner_email
    from
        {{ ref('stg_deel_public_eor__eors') }} as eor
        left join eor_profile_info as ep
            on eor.eor_id = ep.eor_id
        left join {{ ref('stg_deel_public__legal_entity_additional_data') }} as ads
            on eor.legal_entity_id = ads.legal_entity_id
        left join {{ ref('stg_deel_public__legal_entity_additional_data_profiles') }} as pro
            on
                ads.legal_entity_additional_data_id = pro.additionaldataid
                and pro.type = 'CORE_OPS'
        left join {{ ref('stg_deel_public__profile') }} as p
            on pro.profileid = p.profile_id
        left join {{ ref('stg_deel_public__legal_entities') }} as le
            on eor.legal_entity_id = le.legal_entity_id
    group by 1, 2
),

final as (
    select

        -- Primary key
        eor.eor_id,

        -- IDs
        eor.profile_id as eor_profile_id,
        eor.team_id,
        eor.eor_taxdata_id,
        eor.last_health_provider_id,
        eor.icp_id,
        eor.legal_entity_id,
        eor.billing_legal_entity_id,
        ep.legal_entity_vat_id,

        -- Strings
        eor.country,
        case
            when eor.is_affiliate = 'true' then 'affiliate'
            when eor.is_deel = 'true' then 'deel'
            else 'partner'
        end as eor_type,
        eor.health_insurance_status,
        eor.quote_currency,
        eor.payroll_cycle_type,
        eor.pay_day_type,
        eor.signatory_position,
        eor.sample_ea_file_name,
        eor.internal_name as eor_internal_name,
        ep.eor_name,
        ep.eor_email,
        ep.eor_legal_name,
        ep.eor_state,
        ep.eor_city,
        ep.eor_address,
        ep.eor_zip,
        ep.signer_name_on_sow_and_ea,
        ep.icp_name,
        ai.eor_legal_entity_name,
        ep.legal_entity_phone_number,
        ep.legal_entity_registration_number,
        ep.billing_legal_entity_name,
        ai.core_ops_country_owner_name,
        ai.core_ops_country_owner_email,

        -- Numerics
        eor.original_eor_management_commission,
        eor.payment_due_day,
        eor.first_payroll_lock,
        eor.second_payroll_lock,
        eor.first_payroll_end,
        eor.pay_day,

        -- Booleans
        eor.is_deel,
        eor.is_affiliate,
        eor.is_enabled,
        eor.has_health_insurance,
        eor.has_work_visa,
        eor.is_deposit_accrual_enabled,
        eor.is_internal,
        eor.is_invoice_breakdown_enabled,
        eor.is_countersign_enabled,
        eor.is_auto_quote_validation_enabled,
        eor.is_employee_agreement_countersign_enabled,

        -- Timestamps
        eor.auto_quote_validation_enabled_at

    from
        {{ ref('stg_deel_public_eor__eors') }} as eor
        left join eor_profile_info as ep
            on eor.eor_id = ep.eor_id
        left join additional_info as ai
            on eor.legal_entity_id = ai.legal_entity_id
)

select *
from final
