-- dim_healthcare_ben_out.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
    tags = ['daily']
) }}

with dim_organization as (
    select *
    from {{ ref('dim_organization') }}
    where total_contracts_ever > 0 or account_id is not null
),

final as (
    select
        c.contract_oid,
        ct.first_name,
        employee_contract_additional_info.middle_name as middle_name,
        ct.last_name as last_name,
        (to_date(ct.birth_date)) as birth_date,
        employee_contract_additional_info.gender as gender,
        ct.street as street,
        case
              when (ct.residential_country) = 'CA' then
                insert(replace(replace(upper(ct.zip), ' ', ''), 'AB,', ''), 4, 0, ' ')
              else ct.zip
        end as zip,
        ct.city as city,
        ecb.employee_nationality as employee_nationality,
        ecb.employment_country as employment_country,
        ct.email as email,
        ct.phone_number as phone_number,
        coalesce(employee_contract_additional_info.national_insurance_number, employee_contract_additional_info.tax_payer_number,
            employee_contract_additional_info.cpr_social_security_number, employee_contract_additional_info.cpr_social_security_number,
            employee_contract_additional_info.id_number)
        as national_insurance_number_ben,
        c.currency as contract_currency,
        case
            when (eor.is_internal) = false then ecb.salary
            else -1
        end as salary,
        (to_date(ecb.salary_effective_at)) as salary_effective_date,
        employee_bank_info.account_number,
        employee_bank_info.account_number_type,
        employee_bank_info.bank_code_1 as bank_code,
        employee_bank_info.bank_code_1_type as bank_code_type,
        employee_bank_info.bank_name,
        organization.name as company_name,
        ecb.job_title as job_title,
        max(case when benefit.name = 'Life Insurance' then provider_plan.name end) as life_insurance,
        max(case when benefit.name = 'Healthcare' then provider_plan.name end) as health_insurance,
        coalesce((to_date(cast(ecb.actual_start_date as timestamp_ntz))), (to_date(c.effective_date))) as benefit_effective_date,
        (to_date(case
              when (cast(eor_contract_benefits.ended_at as timestamp_ntz)) is not null then (cast(eor_contract_benefits.ended_at as timestamp_ntz))
              when (eor_termination_flows.status) = 'CANCELLED' then null
              when (ecb.end_date) < current_date() then coalesce((eor_termination_flows.end_date), (ecb.end_date))
              else coalesce((eor_termination_flows.end_date), (to_char(date_trunc('second', c.completed_at), 'YYYY-MM-DD HH24:MI:SS')))
        end)) as eor_benefit_end_date,
        (to_date(ecb.start_end_date_updated_at)) as start_end_date_updated_date
    from {{ ref('fact_eor_contracts') }} as ecb
    left join {{ ref('fact_contracts') }} as c
        on ecb.contract_id = c.contract_id
    left join {{ ref('dim_profile') }} as ct
        on (ecb.employee_profile_id) = (ct.profile_id)
    left join {{ ref('fact_contracts') }} as ec
        on (ecb.employee_contract_id) = (ec.contract_id)
    left join {{ ref('eor_termination_flows') }} as eor_termination_flows
        on (ecb.eor_contract_id) = (eor_termination_flows.eor_contract_id)
          and (eor_termination_flows.status) != 'CANCELLED'
    left join {{ ref('dim_eors') }} as eor
        on (ecb.eor_id) = (eor.eor_id)
    left join {{ ref('fact_eor_contract_benefits') }} as eor_contract_benefits
        on (ecb.eor_contract_id) = (eor_contract_benefits.eor_contract_id)
    left join {{ ref('dim_provider_plans') }} as provider_plan
        on (eor_contract_benefits.client_selected_plan_id) = (provider_plan.provider_plan_id)
    left join {{ ref('dim_benefit_providers') }} as benefit_provider
        on (benefit_provider.benefit_provider_id) = (provider_plan.benefit_provider_id)
    left join {{ ref('dim_benefits') }} as benefit
        on (benefit.benefit_id) = (benefit_provider.benefit_id)
    left join dim_organization as organization
        on (organization.organization_id) = (c.organization_id)
    left join {{ ref('dim_employee_bank_info') }} as employee_bank_info
        on (employee_bank_info.employee_profile_id) = (ecb.employee_profile_id)
        and (employee_bank_info.status) = 'approved'
    left join {{ ref('dim_employee_contract_additional_info') }} as employee_contract_additional_info
        on (ecb.employee_contract_id) = (employee_contract_additional_info.employee_contract_id)
    where (ecb.employment_country) in ('GB', 'ID', 'PT', 'SG', 'TH') and (((
              (to_date(case
              when (cast(eor_contract_benefits.ended_at as timestamp_ntz)) is not null then (cast(eor_contract_benefits.ended_at as timestamp_ntz))
              when (eor_termination_flows.status) = 'CANCELLED' then null
              when (ecb.end_date) < current_date() then coalesce((eor_termination_flows.end_date), (ecb.end_date))
              else coalesce((eor_termination_flows.end_date), (to_char(date_trunc('second', c.completed_at), 'YYYY-MM-DD HH24:MI:SS')))
            end
            )) >= current_date()
              or (c.status) in ('in_progress', 'processing_payment')
              or ((c.status) in ('completed', 'cancelled', 'user_cancelled')
                and (to_date(case
              when (eor_termination_flows.status) = 'CANCELLED' then null
              when (ecb.end_date) < current_date() then coalesce((eor_termination_flows.end_date), (ecb.end_date))
              else coalesce((eor_termination_flows.end_date), (to_char(date_trunc('second', c.completed_at), 'YYYY-MM-DD HH24:MI:SS')))
            end
            )) >= current_date())
              )
              and (cast(c.client_signed_at as timestamp_ntz)) is not null
              and (cast(c.contractor_signed_at as timestamp_ntz)) is not null
              and (cast(ec.client_signed_at as timestamp_ntz)) is not null
              and (cast(ec.contractor_signed_at as timestamp_ntz)) is not null
          ) and (eor.eor_type in ('affiliate', 'deel')) and
            (
                ((benefit_provider.name) like '%Ben%' or (benefit_provider.name) like '%ben%')
                or ((benefit_provider.name) ilike '%AdvanceCare%' or (benefit_provider.name) like '%advancecare%')
                or ((benefit_provider.name) like '%Allianz Health%' or (benefit_provider.name) like '%Allianz%Health%')
                or ((benefit_provider.name) like '%Tokio Marine%')
                or ((benefit_provider.name) like '%Great Eastern Life Insurance%')
                or ((benefit_provider.name) like '%Canada Life%')
            )
            and
                ((benefit.name) is null or (benefit.name) = 'Healthcare' or (benefit.name) = 'Life Insurance')
            and (ct.profile_id) is not null
            and (provider_plan.provider_plan_id) is not null)
    group by all -- noqa
)

select *
from final
