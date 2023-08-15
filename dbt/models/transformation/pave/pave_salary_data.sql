-- pave_salary_data.sql

{{ config(
    materialized = 'table',
    schema = 'pave',
    tags = ['pave_ext']
) }}

with eor_contracts as (
    select
        ec.contract_id,
        ec.employee_profile_id as profile_id,
        fc.hris_profile_id,
        ec.employee_email,
        ec.job_title,
        sow.seniority_id,
        fc.organization_id,
        fc.country as contract_country,
        fc.contract_type,
        fc.status as contract_status,
        fc.created_at,
        fc.effective_date,
        fc.completed_at
    from
        {{ ref('fact_eor_contracts') }} as ec
        join {{ ref('fact_contracts') }} as fc on fc.contract_id = ec.contract_id
        join {{ ref('fact_contracts') }} as fce on fce.contract_id = ec.employee_contract_id
        left join {{ ref('fact_eor_sow') }} as sow on sow.eor_contract_id = ec.eor_contract_id and sow.status = 'active'
),


worker_info as (
    select
        first_name,
        last_name,
        email as worker_email,
        profile_id as worker_profile_id,
        city as worker_city,
        country as worker_country
    from {{ ref('dim_profile') }}
    where profile_type != 'client'
    -- to remove deups when multiple accounts created with the same email
    qualify row_number() over(partition by email order by created_at desc) = 1
),

org_info as (
    select
        organization_id,
        name as company_name,
        company_segment,
        industry as company_industry
    from {{ ref('dim_organization') }}
),

latest_work_statement_info as (
    select
        contract_id,
        scope as latest_scope_of_work,
        rate as latest_rate,
        scale as latest_scale,
        currency as latest_currency,
        cycle_scale as latest_cycle_scale,
        cycle_end_type as latest_cycle_end_type,
        first_cycle_day as latest_first_cycle_day,
        second_cycle_day as latest_second_cycle_day,
        cycle_end as latest_cycle_end,
        first_pay_date as latest_first_pay_date,
        effective_date as latest_effective_date,
        completion_date as latest_completion_date,
        updated_at as latest_update_at
    from {{ ref('fact_work_statements') }}
    -- getting the latest salary for each contract
    qualify row_number() over(partition by contract_id order by created_at desc) = 1
),

latest_equities_info as (
    select
        contract_id,
        amount as equity_amount,
        stocks_number,
        vesting_started_at,
        vesting_total_months,
        vesting_cliff_months
    from {{ ref('dim_equities') }}
    -- getting the latest equity for each contract
    qualify row_number() over(partition by contract_id order by created_at desc) = 1
),

eor_salaries as (
    select
        ec.contract_id,
        et.rate,
        c.currency
    from
        {{ ref('base_eor_contracts') }} as ec
        left join {{ ref('stg_deel_public__contract') }} as c
            on c.contract_id = ec.contract_id
        left join {{ ref('stg_deel_employment__employments') }} as ee
            on ee.contract_oid = c.contract_oid
        left join {{ source('deel_employment', 'employment_terms') }} as et
            on et.employment_id = ee.employment_id
        left join {{ ref('stg_deel_employment__payroll_settings') }} as ps
            on ps.payroll_legal_entity_id = ee.payroll_legal_entity_id
            and ps.icp_id = ee.icp_id
        left join {{ ref('stg_deel_employment__payroll_events') }} as eve
            on eve.payroll_settings_id = ps.payroll_settings_id
            and eve.payroll_event_type = 'regular'
    qualify row_number() over (partition by ec.contract_id order by et.created_at desc) = 1
),

seniority as (
    select
        seniority_id,
        seniority_level,
        seniority_name
    from {{ ref('dim_seniority') }}
),

final as (
    select
        c.profile_id,
        c.contract_id,
        c.job_title,
        wi.worker_city,
        wi.worker_country,
        c.contract_country,
        c.contract_type,
        c.contract_status,
        s.seniority_name,
        s.seniority_level,
        c.created_at as contract_created_at,
        c.effective_date as contract_effective_date,
        c.completed_at as contract_completed_at,

        oi.company_industry,

        coalesce(es.rate, wsi.latest_rate) as latest_rate,
        wsi.latest_scale,
        coalesce(es.currency, wsi.latest_currency) as latest_currency,
        wsi.latest_cycle_scale,

        ei.equity_amount,
        ei.stocks_number,
        ei.vesting_started_at,
        ei.vesting_total_months,
        ei.vesting_cliff_months

    from eor_contracts as c
        left join worker_info as wi
            on c.profile_id = wi.worker_profile_id
        left join worker_info as wi2
            on c.employee_email = wi2.worker_email
        left join org_info as oi
            on c.organization_id = oi.organization_id
        left join latest_work_statement_info as wsi
            on c.contract_id = wsi.contract_id
        left join latest_equities_info as ei
            on c.contract_id = ei.contract_id
        left join eor_salaries as es
            on es.contract_id = c.contract_id
        left join seniority as s
            on s.seniority_id = c.seniority_id

)

select *
from final
where profile_id is not null
