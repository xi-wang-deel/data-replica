-- alert_nps_monthly_quarterly_survey_audience_workers.sql


{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts']
) }}

with dim_organization as (
    select *
    from {{ ref('dim_organization') }}
    where total_contracts_ever > 0 or account_id is not null -- in BI show only organizations with at least 1 contract or SF account
),

base_eor as (
    select
        contractor.first_name as worker_first_name,
        contractor.last_name as worker_last_name,
        contractor.email as worker_email,
        organization.organization_id as organization_organization_id,
        organization.name as organization_company_name,
        --country."NAME" AS "country.country",
        eor_contracts_base.employment_country as employment_country,
        eor_contracts_base.worker_profile_id as contract_worker_profile_id,
        eor_contracts_base.contract_id as contract_contract_id,
        eor_contracts_base.contract_oid as contract_contract_oid,
        --eor_contracts_base.ACTUAL_START_DATE_DD_MM_YYYY::date AS "contract.worker_start_date",
        to_date(eor_contracts_base.actual_start_date_dd_mm_yyyy, 'DD-MM-YYYY') as contract_worker_start_date,
        'EOR' as worker_type,
        datediff(
            month,
            date_trunc('month', contract_worker_start_date),
            date_trunc('month', current_timestamp)
        ) as months_since_active_for_nps

    from {{ ref('dim_eor_contracts') }} as eor_contracts_base
        left join {{ ref('dim_contracts') }} as contract
            on eor_contracts_base.contract_id = contract.contract_id
        left join {{ ref('dim_profile') }} as contractor
            on eor_contracts_base.worker_profile_id = contractor.profile_id
        left join dim_organization as organization
            on contract.organization_id = organization.organization_id
        left join {{ ref('dim_contracts') }} as employee_contract
            on eor_contracts_base.eor_employee_contract_id = employee_contract.contract_id
    where
        eor_contracts_base.eor_type in ('affiliate', 'deel')
        and eor_contracts_base.sow_status = 'active'
        and (not eor_contracts_base.is_internal or eor_contracts_base.is_internal is null)
        and contract_worker_start_date < dateadd('day', 0, current_date())
        and eor_contracts_base.termination_active_termination_step is null
        and contract.status in ('in_progress', 'processing_payment')
        and eor_contracts_base.organization_id != '3536'
    group by contract_worker_start_date, 1, 2, 3, 4, 5, 6, 7, 8, 9
),

base_gp as (
    select
        dim_profile.first_name as worker_first_name,
        dim_profile.last_name as worker_last_name,
        dim_profile.email as worker_email,
        dim_organization.organization_id as organization_organization_id,
        dim_organization.name as organization_company_name,
        dim_gp_employments.employment_country as employment_country,
        fact_gp_employments_activity.contractor_profile_id as contract_worker_profile_id,
        fact_gp_employments_activity.gp_contract_id as contract_contract_id,
        fact_gp_employments_activity.contract_oid as contract_contract_oid,
        int_deel_employment_enriched.deel_payroll_start_date::date as contract_worker_start_date,
        'GP' as worker_type,
        datediff(
            month,
            date_trunc('month', contract_worker_start_date),
            date_trunc('month', current_timestamp)
        ) as months_since_active_for_nps

    from {{ ref('fact_gp_employments_activity') }} as fact_gp_employments_activity
        left join {{ ref('dim_gp_employments') }} as dim_gp_employments
            on fact_gp_employments_activity.contract_oid = dim_gp_employments.contract_oid
        left join {{ ref('int_deel_employment_enriched') }} as int_deel_employment_enriched
            on fact_gp_employments_activity.contract_oid = int_deel_employment_enriched.contract_oid
        left join dim_organization
            on fact_gp_employments_activity.payroll_organization_id = dim_organization.organization_id
        left join {{ ref('dim_profile') }} as dim_profile
            on dim_gp_employments.contractor_profile_id = dim_profile.profile_id
    where
        contract_worker_start_date >= to_date(to_timestamp('2024-03-01'))
        and fact_gp_employments_activity.activity_date < to_date(to_timestamp('2024-04-01'))
        and (dim_gp_employments.contract_status) in ('in_progress', 'onboarded')
        and dim_organization.organization_id != '3536'
    group by contract_worker_start_date, 1, 2, 3, 4, 5, 6, 7, 8, 9
),

base_ic as (
    select
        worker.first_name as worker_first_name,
        worker.last_name as worker_last_name,
        worker.email as worker_email,
        organization.organization_id as organization_organization_id,
        organization.name as organization_company_name,
        coalesce(fact_contracts.worker_tax_residence_country, fact_contracts.worker_country) as employment_country,
        fact_contracts.worker_profile_id as contract_worker_profile_id,
        fact_contracts.contract_id as contract_contract_id,
        fact_contracts.contract_oid as contract_contract_oid,

        --fact_contracts."STATUS" AS "contract.status",
        fact_contracts.effective_date::date as contract_worker_start_date,
        'IC' as worker_type,
        datediff(
            month,
            date_trunc('month', fact_contracts.effective_date::date),
            date_trunc('month', current_timestamp)
        ) as months_since_active_for_nps

    from {{ ref('dim_contracts') }} as fact_contracts
        left join dim_organization as organization
            on fact_contracts.organization_id = organization.organization_id
        left join {{ ref('dim_profile') }} as worker
            on fact_contracts.worker_profile_id = worker.profile_id
    where
        fact_contracts.effective_date < dateadd('day', 0, current_date())
        and fact_contracts.status = 'in_progress'
        and (
            worker.email != 'employ@deel.com'
            and worker.email not like '%@deel.com%'
            or worker.email is null
        )
        and (
            case
                when worker.profile_type = 'contractor' and worker.is_employee = true
                    then 'eor_employee'
                else worker.profile_type
            end
        ) = 'contractor'
        and organization.organization_id != '3536'
    group by
        to_date(fact_contracts.expected_end_date),
        to_date(fact_contracts.effective_date),
        to_date(cast(fact_contracts.worker_signed_at as timestamp_ntz)),
        to_date(fact_contracts.first_payment_at),
        1,
        2,
        3,
        4,
        5,
        6,
        7,
        8,
        9
),

combined as (

    select
        *,
        date_trunc('month', current_timestamp)::date as current_month_of_survey_sendout
    from base_eor
    where
        months_since_active_for_nps % 3 = 0
        and months_since_active_for_nps != 0
        and worker_email not in ('miguel@miguelgoiriz.com')

    union all

    select
        *,
        date_trunc('month', current_timestamp)::date as current_month_of_survey_sendout
    from base_gp
    where
        months_since_active_for_nps % 3 = 0
        and months_since_active_for_nps != 0
        and worker_email not in ('miguel@miguelgoiriz.com')

    union all

    select
        *,
        date_trunc('month', current_timestamp)::date as current_month_of_survey_sendout
    from base_ic
    where
        months_since_active_for_nps % 3 = 0
        and months_since_active_for_nps != 0
        and organization_company_name != 'Deel HQ'

    order by months_since_active_for_nps asc
)

select *
from
    combined
