-- rpt_avg_us_salaries_by_state.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    on_schema_change='append_new_columns',
    full_refresh = false,
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'policy',
    tags = ['monthly']
) }}


with eor_contracts as (
    select
        'eor' as type,
        fc.contract_oid,
        fc.organization_id,
        coalesce(employee.residential_province, contractor.residential_province) as state
    from
        {{ ref('int_contracts') }} as fc
        left join {{ ref('int_eor_contracts') }} as ec
            on fc.contract_id = ec.contract_id
        left join {{ ref('int_contracts') }} as fce
            on ec.eor_employee_contract_id = fce.contract_id
        left join {{ ref('dim_profile') }} as employee
            on
                fce.worker_profile_id = employee.profile_id
                and fc.contract_type = 'eor'
        left join {{ ref('dim_profile') }} as contractor
            on
                fc.worker_profile_id = contractor.profile_id
                and fc.contract_type != 'eor'
    where
        fc.is_active_now = true
        and fc.contract_type != 'employee'
        and fc.contract_type = 'eor'
        and coalesce(employee.country, contractor.country) = 'US'
    group by all
),

latest_work_statement_info as (
    select
        contract_id,
        rate,
        scale,
        currency,
        effective_date
    from {{ ref('fact_work_statements') }}
    -- getting the latest salary for each contract
    qualify row_number() over (partition by contract_id order by created_at desc) = 1
),

ic_salary_data as ( -- this cte gets salary data for IC contracts as the salary information is in the Work statement table
    select
        'ic' as type,
        fc.contract_id,
        fc.contract_oid,
        fc.organization_id,
        e.residential_province as worker_state,
        coalesce(e.country, e.citizen_country) as country,
        ws.rate,
        ws.scale,
        ws.currency,
        round(ws.rate / fx.fx_rate) as usd_rate,
        case
            when ws.scale = 'hourly' then usd_rate * 2000
            when ws.scale = 'daily' then usd_rate * 250
            when ws.scale = 'weekly' then usd_rate * 50
            when ws.scale in ('biweekly', 'semimonthly') then usd_rate * 24
            when ws.scale = 'monthly' then usd_rate * 12
        end as annualized_salary_usd
    from
        {{ ref('int_contracts') }} as fc
        left join latest_work_statement_info as ws
            on fc.contract_id = ws.contract_id
        left join {{ ref('dim_profile') }} as e
            on fc.worker_profile_id = e.profile_id
        left join {{ ref('int_forex') }} as fx
            on
                fx.conversion_date::date = ws.effective_date::date
                and ws.currency = fx.to_currency
    where
        fc.contract_type in ('ongoing_time_based', 'payg_milestones', 'payg_tasks', 'pay_as_you_go_time_based')
        and e.country = 'US'
        and ws.rate > 1
        and length(ws.scale) > 1
        and ws.scale != 'custom'
),

emp_salary_data as ( -- this cte gets salary data for both EOR and GP as both are stored in the Employment schema now
    select
        case
            when em.gp_contract_id is not null then 'gp'
            when ec.contract_oid is not null then 'eor'
            else 'misc' end
            as type,
        em.contract_oid,
        coalesce(le.organization_id, ec.organization_id) as organization_id,
        coalesce(a.state, ec.state) as worker_state,
        a.country,
        et.rate,
        et.pay_currency,
        et.scale,
        case
            when et.scale = 'annual' then et.rate
            when et.scale = 'monthly' then et.rate * 12
            when et.scale = 'biweekly' then et.rate * 24
        end as annualized_salary_usd
    from
        {{ ref('stg_deel_employment__employments') }} as em
        left join {{ ref('stg_deel_employment__employees') }} as ee
            on em.employee_id = ee.employee_id
        left join {{ ref('stg_deel_public__addresses') }} as a
            on ee.address_id = a.address_id
        left join {{ ref('stg_deel_employment__employment_terms') }} as et
            on
                em.employment_id = et.employment_id
                and et.status = 'ACTIVE'
        left join eor_contracts as ec
            on em.contract_oid = ec.contract_oid
        left join {{ ref('stg_deel_public__legal_entities') }} as le
            on em.payroll_legal_entity_id = le.legal_entity_id
    where
        (a.country = 'US' or ec.contract_oid is not null)
        and em.employment_status = 'ACTIVE'
        and et.pay_currency = 'USD'
        and et.scale in ('monthly', 'annual', 'biweekly')
    group by all
),

union_data as (
    select
        type,
        contract_oid,
        organization_id,
        country,
        worker_state,
        annualized_salary_usd
    from emp_salary_data
    where country = 'US'

    union all

    select
        type,
        contract_oid,
        organization_id,
        country,
        worker_state,
        annualized_salary_usd
    from ic_salary_data
    where country = 'US'
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['us.abbreviation', 'ud.type', 'current_timestamp()']) }} as unique_key,
        us.abbreviation as worker_state,
        ud.type,
        count(distinct ud.contract_oid) as count_employees,
        count(distinct ud.organization_id) as count_organizations,
        round(count_employees / count_organizations, 2) as avg_employees_per_org,
        round(avg(ud.annualized_salary_usd)) as avg_annualized_salary_usd,
        round(median(ud.annualized_salary_usd)) as median_annualized_salary_usd,
        current_timestamp as inserted_at
    from {{ ref('us_states') }} as us
        left join union_data as ud
            on us.abbreviation = ud.worker_state
    group by all
)

select *
from final
{% if is_incremental() %}
    where date_trunc(day, inserted_at) > (select max(date_trunc(day, inserted_at)) from {{ this }} where inserted_at is not null)
{% endif %}
