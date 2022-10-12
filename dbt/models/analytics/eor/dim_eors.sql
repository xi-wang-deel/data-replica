{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["hourly", "eor"]
) }}


with eor_profile_info as (
    select
        eor.eor_id,
        iff(p.name = 'Deel', p.name || ' ' || p.country, p.name) as eor_name,
        p.email as eor_email,
        p.legal_company_name as eor_legal_name
    from
        {{ active_snapshot('eor_snapshot') }} eor
        left join {{ ref('base_profile') }} p
            on eor.profile_id = p.profile_id
),

additional_info as (
    select
        eor.legal_entity_id,
        array_agg(p.name) as core_ops_country_owner_name,
        array_agg(p.email) as core_ops_country_owner_email
    from
        {{ active_snapshot('eor_snapshot') }} eor
        left join eor_profile_info ep on eor.eor_id = ep.eor_id
        left join {{ active_snapshot('legal_entity_additional_data_snapshot') }} ads on ads.legal_entity_id = eor.legal_entity_id and ads._fivetran_deleted = false
        left join {{ source('deel_public', 'legalentityadditionaldataprofiles') }} pro on pro.additionaldataid = ads.legal_entity_additional_data_id and pro._fivetran_deleted = false and pro.type = 'CORE_OPS'
        left join {{ ref('base_profile') }} p on pro.profileid = p.profile_id
    group by 1
)

select
    eor.eor_id,
    eor.profile_id as eor_profile_id,
    eor.team_id,
    eor.eor_taxdata_id,
    eor.last_health_provider_id,
    eor.icp_id,
    eor.legal_entity_id,
    eor.billing_legal_entity_id,
    eor.country,
    eor.original_eor_management_commission,
    eor.is_deel,
    eor.is_affiliate,
    case
        when eor.is_affiliate = 'true' then 'affiliate'
        when eor.is_deel = 'true' then 'deel'
        else 'partner'
    end as eor_type,
    eor.is_enabled,
    eor.has_health_insurance,
    eor.payment_due_day,
    eor.has_work_visa,
    eor.is_deposit_accrual_enabled,
    eor.quote_currency,
    eor.is_internal,
    eor.first_payroll_lock,
    eor.second_payroll_lock,
    eor.first_payroll_end,
    eor.payroll_cycle_type,
    eor.is_invoice_breakdown_enabled,
    eor.pay_day_type,
    eor.pay_day,
    -- EOR Profile details
    ep.eor_name,
    ep.eor_email,
    ep.eor_legal_name,
    -- Additional country data
    ai.core_ops_country_owner_name,
    ai.core_ops_country_owner_email
from
    {{ active_snapshot('eor_snapshot') }} eor
    left join eor_profile_info ep on eor.eor_id = ep.eor_id
    left join additional_info ai on ai.legal_entity_id = eor.legal_entity_id

