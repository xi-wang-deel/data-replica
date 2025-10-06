-- rpt_high_salary_contracts.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    full_refresh = false,
    on_schema_change = 'append_new_columns',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['risky_payments']
) }}

with forex as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate as fx
    from {{ ref('int_forex') }}
),

enriched_contracts as (
    select
        fc.contract_id,
        fc.contract_oid,
        fc.worker_name as employee_or_contractor_name,
        fc.job_title_name as job_title,
        o.name as organization_name,
        fc.contract_country as employment_country,
        fc.contract_type_group,
        fc.compensation_currency as currency,
        fc.status as contract_status,
        fc.created_at,
        fc.activated_at,
        fc.effective_date,
        fc.admin_dash_link,
        fc.is_active_now
    from
        {{ ref('int_contracts') }} as fc
        left join {{ ref('dim_legal_entity') }} as le
            on fc.client_legal_entity_id = le.legal_entity_id
        left join {{ ref('dim_organization') }} as o
            on le.organization_id = o.organization_id
    where
        fc.status not in ('user_cancelled', 'cancelled', 'completed', 'rejected')
),

latest_work_statement_info as (
    select
        contract_id,
        rate as latest_rate,
        currency as latest_currency,
        cycle_scale as latest_cycle_scale
    from {{ ref('fact_work_statements') }}
    where
        cycle_scale in ('monthly', 'semimonthly', 'weekly', 'biweekly')
        and latest_rate > 0
    -- getting the latest salary for each IC contract
    qualify row_number() over (partition by contract_id order by created_at desc) = 1
),

gp_contracts as (
    select
        ec.contract_id,
        emp.contract_oid,
        ec.employee_or_contractor_name,
        et.job_title,
        ec.organization_name,
        ec.employment_country,
        'global_payroll' as contract_type,
        ec.contract_status,
        iff(et.scale = 'annual', et.rate / forex.fx, (et.rate / forex.fx) * 12) as annual_rate_usd,
        ec.created_at,
        ec.activated_at,
        et.effective_date,
        ec.admin_dash_link,
        ec.is_active_now
    from {{ ref('stg_deel_employment__employments') }} as emp
        left join {{ ref('stg_deel_employment__employment_terms') }} as et
            on emp.employment_id = et.employment_id
        left join enriched_contracts as ec
            on emp.contract_oid = ec.contract_oid
        left join forex
            on
                ec.currency = forex.to_currency
                and forex.conversion_date = date(et.effective_date)
    where
        emp.employment_status = 'ACTIVE'
        and et.status = 'ACTIVE'
        and et.scale in ('annual', 'monthly')
        and ec.organization_name not ilike ('%Deel%')
        and emp.gp_contract_id is not null
        and annual_rate_usd > 300000
),

eor_contracts as (
    select
        fec.contract_id,
        ec.contract_oid,
        fec.worker_name as employee_or_contractor_name,
        fec.job_title,
        ec.organization_name,
        fec.employment_country,
        ec.contract_type_group as contract_type,
        ec.contract_status,
        fec.compensation_rate_usd as annual_rate_usd,
        fec.created_at,
        fec.activated_at,
        ec.effective_date,
        ec.admin_dash_link,
        ec.is_active_now
    from
        {{ ref('int_eor_contracts') }} as fec
        inner join enriched_contracts as ec
            on fec.contract_id = ec.contract_id
    where fec.compensation_rate_usd > 300000
),

ic_contracts as (
    select
        ec.contract_id,
        ec.contract_oid,
        ec.employee_or_contractor_name,
        ec.job_title,
        ec.organization_name,
        ec.employment_country,
        ec.contract_type_group as contract_type,
        ec.contract_status,
        ec.created_at,
        ec.activated_at,
        ec.effective_date,
        ec.admin_dash_link,
        wsi.latest_rate / forex.fx as rate_usd,
        case
            when wsi.latest_cycle_scale = 'monthly' then rate_usd * 12
            when wsi.latest_cycle_scale = 'semimonthly' then rate_usd * 24
            when wsi.latest_cycle_scale = 'weekly' then rate_usd * 52
            when wsi.latest_cycle_scale = 'biweekly' then rate_usd * 25.5
        end as annual_rate_usd,
        ec.is_active_now,
    from
        enriched_contracts as ec
        left join latest_work_statement_info as wsi
            on ec.contract_id = wsi.contract_id
        left join forex
            on
                wsi.latest_currency = forex.to_currency
                and forex.conversion_date = date(ec.created_at)
    where
        ec.contract_type_group in ('milestone', 'payg', 'fixed')
        and annual_rate_usd > 300000

),

final as (
    select
        *,
        current_timestamp(2) as inserted_at
    from eor_contracts

    union

    select
        contract_id,
        contract_oid,
        employee_or_contractor_name,
        job_title,
        organization_name,
        employment_country,
        contract_type,
        contract_status,
        annual_rate_usd,
        created_at,
        activated_at,
        effective_date,
        admin_dash_link,
        is_active_now,
        current_timestamp(2) as inserted_at
    from ic_contracts

    union

    select
        *,
        current_timestamp(2) as inserted_at
    from gp_contracts
)

select *
from final
{% if is_incremental() %}
    where created_at > (select max(created_at) from {{ this }})
{% endif %}
