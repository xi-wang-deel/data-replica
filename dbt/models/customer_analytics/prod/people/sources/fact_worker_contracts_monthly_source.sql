-- fact_worker_contracts_monthly_source.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'ddd_people',
    tags = ['ddd']
    )
}}

/*

General Logic:

- List contracts as active on months between their start date and end date
- Populate the is_on_deel boolean based on the following logic:
  -  For IC and EOR, this boolean is always true
  -  For GP, this boolean is true from the date that the contract's first payroll cycle on Deel started
  -  For HRIS and CMOD, this boolean is true from the date that the contracts were uploaded to the Deel Platform
  -  For PEO, this boolean is true from the date that Deel PEO functionality started for the contract (typically corresponds to payroll)

 */

with contracts as (

    select
        c.contract_id,
        c.contract_oid,
        c.hris_profile_id,
        teams.organization_id,
        c.contract_type_main,
        he.start_date,
        coalesce(he.start_date, c.effective_date) as first_work_date,
        coalesce(he.completion_date, c.completion_date) as expected_end_date,
        coalesce(ct.termination_end_date, c.completed_at) as actual_end_date,
        case
            when
                actual_end_date is null
                and expected_end_date < current_date
                and c.status not in ('cancelled', 'completed', 'user_cancelled', 'rejected')
                then null
            else coalesce(actual_end_date, expected_end_date)
        end as end_date,
        c.created_at,
        c.timezone
    from {{ ref('stg_deel_public__contract') }} as c
        left join {{ ref('stg_deel_public__hris_employments') }} as he
            on c.contract_oid = he.contract_oid
        left join {{ ref('stg_deel_public__teams') }} as teams
            on c.team_id = teams.team_id
        left join {{ ref('ddd_int_terminations') }} as ct
            on c.contract_id = ct.contract_id

),

ic_milestones as (

    select
        contract_id,
        hris_profile_id,
        organization_id,
        contract_type_main,
        first_work_date,
        first_work_date as on_deel_at,
        expected_end_date,
        actual_end_date,
        end_date,
        created_at
    from contracts
    where contract_type_main = 'ic'

),

eor_milestones as (

    select
        c.contract_id,
        c.hris_profile_id,
        c.organization_id,
        c.contract_type_main,
        coalesce(
            c.start_date,
            convert_timezone(
                c.timezone,
                es.late_start_date
            ),
            convert_timezone(
                c.timezone,
                coalesce(es.start_date, bec.start_date)
            ),
            c.first_work_date
        )::date as actual_start_date,
        actual_start_date as on_deel_at,
        c.expected_end_date,
        c.actual_end_date,
        c.end_date,
        c.created_at
    from contracts as c
        inner join {{ ref('stg_deel_public__eor_contracts') }} as bec
            on c.contract_id = bec.contract_id
        left join contracts as empc
            on bec.employee_contract_id = empc.contract_id
        left join {{ ref('stg_deel_public_eor__eor_sow') }} as es
            on
                bec.eor_contract_id = es.eor_contract_id
                and es.status = 'active'
        left join {{ ref('stg_deel_public_eor__eors') }} as eors
            on bec.eor_id = eors.eor_id
    where c.contract_type_main = 'eor'

),

gp_milestones as (

    select
        c.contract_id,
        c.hris_profile_id,
        c.organization_id,
        c.contract_type_main,
        c.start_date,
        c.first_work_date,
        min(pe.cycle_start_date) as on_deel_at,
        c.expected_end_date,
        c.actual_end_date,
        c.end_date,
        c.created_at
    from contracts as c
        left join {{ ref('stg_deel_employment__employments') }} as e
            on c.contract_oid = e.contract_oid
        left join {{ ref('stg_deel_employment__employment_payroll_events') }} as epe
            on e.employment_id = epe.employment_id
        inner join {{ ref('stg_deel_employment__payroll_events') }} as pe
            on epe.payroll_event_id = pe.payroll_event_id
    where c.contract_type_main = 'gp'
    group by all

),

hris_and_cmod_milestones as (

    select
        contract_id,
        hris_profile_id,
        organization_id,
        contract_type_main,
        first_work_date,
        created_at as on_deel_at,
        expected_end_date,
        actual_end_date,
        end_date,
        created_at
    from contracts
    where contract_type_main in ('hris', 'cmod')

),

peo_milestones as (

    select
        c.contract_id,
        c.hris_profile_id,
        c.organization_id,
        c.contract_type_main,
        coalesce(c.first_work_date, peo.peo_start_date) as first_work_date,
        to_timestamp_ntz(peo.prism_active_date) as on_deel_at,
        c.expected_end_date,
        coalesce(c.actual_end_date, to_timestamp_ntz(peo.deactivated_at)) as actual_end_date,
        coalesce(c.actual_end_date, to_timestamp_ntz(peo.deactivated_at), c.expected_end_date) as end_date,
        c.created_at
    from contracts as c
        inner join {{ ref('stg_deel_peo__peo_contracts') }} as peo
            on c.contract_id = peo.deel_contract_id
    where c.contract_type_main = 'peo'

),

contract_union as (

    select
        contract_id,
        hris_profile_id,
        organization_id,
        contract_type_main,
        first_work_date,
        on_deel_at,
        expected_end_date,
        actual_end_date,
        end_date,
        created_at
    from ic_milestones

    union all

    select
        contract_id,
        hris_profile_id,
        organization_id,
        contract_type_main,
        actual_start_date as first_work_date,
        on_deel_at,
        expected_end_date,
        actual_end_date,
        end_date,
        created_at
    from eor_milestones

    union all

    select
        contract_id,
        hris_profile_id,
        organization_id,
        contract_type_main,
        first_work_date,
        on_deel_at,
        expected_end_date,
        actual_end_date,
        end_date,
        created_at
    from gp_milestones

    union all

    select
        contract_id,
        hris_profile_id,
        organization_id,
        contract_type_main,
        first_work_date,
        on_deel_at,
        expected_end_date,
        actual_end_date,
        end_date,
        created_at
    from hris_and_cmod_milestones

    union all

    select
        contract_id,
        hris_profile_id,
        organization_id,
        contract_type_main,
        first_work_date,
        on_deel_at,
        expected_end_date,
        actual_end_date,
        end_date,
        created_at
    from peo_milestones

),

date_spine as (

    select dateadd(month, seq4(), '1980-01-01 00:00:00') as month
    from table(generator(rowcount => 1200))

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['d.month', 'c.contract_id']) }} as unique_key,
        d.month,
        c.contract_id,
        c.contract_type_main as contract_type,
        c.hris_profile_id,
        c.organization_id,
        d.month >= date_trunc(month, c.on_deel_at) as is_on_deel,
        c.first_work_date,
        c.expected_end_date,
        c.actual_end_date,
        c.end_date
    from date_spine as d
        inner join contract_union as c
            on d.month between date_trunc(month, c.first_work_date) and date_trunc(month, coalesce(c.end_date, current_date))

)

select *
from final
