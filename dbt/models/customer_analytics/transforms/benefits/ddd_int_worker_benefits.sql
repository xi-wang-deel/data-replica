-- ddd_int_worker_benefits.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'int_ddd_benefits',
    tags = ['ddd', 'ddd_source'],
    enabled = False
    )
}}

with last_ingests as (

    select
        created_at,
        contract_id
    from {{ ref('stg_deel_benefits__contract_benefit_ingests') }}
    qualify row_number() over (partition by contract_id order by created_at desc) = 1

),

contract_benefits_deduplicated as (

    select *
    from {{ ref('stg_deel_benefits__contract_benefits') }}
    -- Use this qualify to work-around a recent re-factor by Benefits engineers, where the ba_contract_benefit_id for a single enrollment
    -- changes as details (e.g. status) also change. A single enrollment can be identified with contract_id, benefit_id, coverage_start_at
    qualify row_number() over (partition by contract_id, benefit_id, coverage_start_at order by effective_to desc nulls first) = 1

),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['ecb.contract_id', 'ecb.benefit_id', 'ecb.coverage_start_at']) }} as unique_key,
        ecb.ba_contract_benefit_id as benefit_id,
        c.contract_id,
        c.contract_oid,
        c.deel_people_id,
        c.organization_id,
        c.organization_uuid,
        c.legal_entity_id,
        c.group_id,
        peo_benefits.peo_employee_benefit_id,
        c.compensation_currency as currency,
        c.contract_type,
        c.contract_category,
        coalesce(client_benefit.name, employee_benefit.name, (
            case
                when peo_benefits.benefit_name = 'Life' then 'Life Insurance'
                when peo_benefits.benefit_name = 'Long-Term Disability' then 'Long Term Disability'
                when peo_benefits.benefit_name = 'Short-Term Disability' then 'Short Term Disability'
                when peo_benefits.benefit_name = 'O' then 'Other'
                else peo_benefits.benefit_name
            end
        )) as benefit_name,
        coalesce(employee_provider.benefit_provider_name, peo_benefits.provider_name) as employee_provider_name,
        coalesce(employee_plan.name, peo_benefits.plan_name) as employee_plan_name,
        year(peo_benefits.coverage_start_date) as benefit_plan_year,

        w.preferred_full_name,
        (
            case
                when c.status in ('cancelled', 'user_cancelled', 'rejected') then 'INACTIVE'
                when es.status is null then c.status
                else es.status
            end
        ) as employee_status,

        (
            case
                when ecb.status is not null and c.contract_type <> 'peo' then ecb.status
                when peo_benefits.status is not null and c.contract_type = 'peo' and peo_benefits.status = 'ACTIVE' then 'ENROLLED'
                when
                    peo_benefits.status is not null and c.contract_type = 'peo' and peo_benefits.status = 'IN_PROGRESS'
                    then 'ENROLLED_PENDING_PROCESS'
                when peo_benefits.status is not null and c.contract_type = 'peo' and peo_benefits.status = 'ELIGIBLE' then 'AWAITING_ENROLLMENT'
                when peo_benefits.status is not null and c.contract_type = 'peo' and peo_benefits.status = 'WAIVED' then 'OPTED_OUT'
                when peo_benefits.status is not null and c.contract_type = 'peo' and peo_benefits.status = 'TERMINATED' then 'EXPIRED'
            end
        ) as enrolment_status,
        -- EOR Benefits
        ingest.created_at as last_ingest_at,
        case
            when c.contract_type = 'peo' then peo_benefits.total_contribution
            when ecb.contract_type = 'EOR' then ecb.employee_total_contribution
        end as payroll_month_total_cost_of_plan,
        case
            when c.contract_type = 'peo' then peo_benefits.premium_cost
            when ecb.contract_type = 'EOR' then ecb.client_total_contribution
        end as payroll_month_contribution_by_client,

        case
            when c.contract_type = 'peo' then peo_benefits.employee_contribution
            when ecb.contract_type = 'EOR' then ecb.employee_total_contribution - ecb.client_total_contribution
        end as payroll_month_contribution_by_employee,
        case
            when c.contract_type = 'peo' then peo_benefits.premium_cost
            when ecb.contract_type = 'EOR' then ecb.client_period_contribution
        end as standard_monthly_contribution_by_client,
        case
            when c.contract_type = 'peo' then peo_benefits.employee_contribution
            when ecb.contract_type = 'EOR' then ecb.employee_period_contribution - ecb.client_period_contribution
        end as standard_monthly_contribution_by_employee,
        case
            when ecb.contract_type = 'EOR' then ecb.employee_period_contribution
            when c.contract_type = 'peo' then peo_benefits.total_contribution
        end as standard_total_monthly_cost_of_plan,
        c.contract_country_code,
        ecb.number_of_dependents as number_of_dependents_on_plan,
        case
            when ecb.contract_type = 'EOR' then '-'
            when ecb.status = 'ENROLLED_PENDING_PROCESS' or ecb.status = 'ENROLLED' then 'JOINER'
            when ecb.status = 'OPTED_OUT_PENDING_PROCESS' or ecb.status = 'OPTED_OUT' then 'LEAVER'
            when ecb.status = 'ENROLLED_PENDING_PROCESS' or ecb.status = 'ENROLLED' then 'JOINER'
            else '-'
        end as change_type,
        -- US Benefits - QLE
        us_employee_qles.event_type as qle_type,
        us_employee_qles.event_date as qle_date,
        us_employee_qles.status as qle_status,
        -- US Benefits - Employee
        --         c_raw.data['additionalInfo']['idNumber']::string as employee_ssn, -- Should we include this? May be PII especially for EOR
        case when c.contract_type = 'eor' then null else ecb.is_employee_tobacco_user end as is_employee_tobacco_user,
        case when c.contract_type = 'eor' then null else ecb.has_employee_disability end as has_employee_disability,

        -- US Benefits - Enrollment info
        ecb.contribution_period as employee_contribution_period,

        case
            when c.contract_type = 'peo' then peo_benefits.employee_contribution
            when ecb.contract_type = 'EOR' then ecb.employee_period_contribution - ecb.client_period_contribution
            else ecb.employee_period_contribution
        end as employee_period_contribution,
        case
            when c.contract_type = 'peo' then peo_benefits.premium_cost
            when ecb.contract_type = 'EOR' then ecb.client_period_contribution
            else ecb.client_period_contribution
        end as client_period_contribution,
        case
            when ecb.contract_type = 'GP' then ecb.employee_total_contribution
            else greatest(ecb.employee_total_contribution - ecb.client_total_contribution, 0)
        end as employee_total_contribution,
        ecb.client_total_contribution as client_total_contribution,
        ecb.employee_coverage_cost as employee_coverage_cost,
        ecb.dependents_coverage_cost as dependents_coverage_cost,
        ecb.rejection_reason as employee_rejection_reason,
        oe.starts_at <= current_date and oe.ends_at >= current_date as is_current_open_enrollment
    from
        {{ source('int_ddd_people', 'ddd_int_worker_contracts') }} as c
        left join {{ source('ddd_people', 'dim_workers_source') }} as w on c.deel_people_id = w.deel_people_id

        -- EOR Benefits
        left join {{ ref('stg_deel_public__eor_contracts') }} as eor_contract on c.contract_id = eor_contract.contract_id
        left join {{ ref('stg_deel_public_eor__eor_sow') }} as es on eor_contract.eor_contract_id = es.eor_contract_id and es.status = 'ACTIVE'
        inner join contract_benefits_deduplicated as ecb on c.contract_id = ecb.contract_id
        left join last_ingests as ingest on c.contract_id = ingest.contract_id
        left join {{ ref('stg_deel_benefits__contract_benefit_offerings') }} as bo on ecb.ba_contract_benefit_id = bo.ba_contract_benefit_id
        left join
            {{ ref('stg_deel_benefits__benefit_provider_plans') }} as employee_plan
            on ecb.selected_benefit_provider_plan_id = employee_plan.ba_benefit_provider_plan_id
        left join {{ ref('stg_deel_benefits__benefit_providers') }} as employee_provider on employee_provider.ba_benefit_provider_id::varchar = ecb.selected_benefit_provider_id::varchar -- Double-check this; it's a UUID joined to an ID
        left join {{ ref('stg_deel_benefits__benefits') }} as employee_benefit on employee_provider.benefit_id = employee_benefit.benefit_id
        left join {{ ref('stg_deel_benefits__open_enrollments') }} as oe on employee_provider.ba_benefit_provider_id = oe.benefit_provider_id
        left join {{ ref('stg_deel_benefits__benefit_providers') }} as client_provider on client_provider.ba_benefit_provider_id::varchar = bo.provider_id::varchar -- Double-check this; it's a UUID joined to an ID
        left join {{ ref('stg_deel_benefits__benefits') }} as client_benefit on client_provider.benefit_id = client_benefit.benefit_id

        -- US Benefits
        left join
            {{ ref('stg_deel_benefits__qualifying_life_events') }} as us_employee_qles
            on c.contractor_profile_id = us_employee_qles.uploaded_by
        left join {{ ref('stg_deel_peo__peo_contracts') }} as peo_contract on c.contract_id = peo_contract.deel_contract_id
        left join {{ ref('stg_deel_peo__peo_employees_benefits') }} as peo_benefits on peo_contract.id = peo_benefits.peo_contract_id
    where
        (ecb.effective_to is null or ecb.effective_to > current_timestamp)
        and ecb.deleted_at is null
        and ecb.ended_at is null
        and (ecb.ba_contract_benefit_id is not null or peo_benefits.peo_employee_benefit_id is not null)
        and c.status not in ('cancelled', 'rejected', 'user_cancelled', 'completed', 'under_review')

    -- Add this qualify because the inclusion of test contracts in the Estuary stream is causing duplicates from QLE table
    qualify row_number() over (partition by unique_key order by qle_date desc) = 1
)

select *
from final
