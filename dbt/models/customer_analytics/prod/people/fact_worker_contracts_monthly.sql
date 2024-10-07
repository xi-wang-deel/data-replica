-- fact_worker_contracts_monthly.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'ddd_people',
    tags = ['ddd'],
    enabled = False
    )
}}

/*

    General Structure for this model. One row per active HRIS profile per active contract per month.

    What is an active HRIS profile?
        coalesce(
            he.start_date < current_date
            and (
                coalesce(ht.termination_end_date, he.contract_completed_at) is null or coalesce(ht.termination_end_date, he.contract_completed_at) >= current_date
            ), false
        ) as is_worker_active,

    We likely need to do this earlier in DAG in an int_worker table. Not sure what will be most performant


*/

with contracts as (

    select
        c.contract_id,
        c.contract_oid,
        c.contract_type_main,
        c.contractor_signed_at as worker_signed_at,
        c.client_signed_at,
        c.completion_date,
        c.completed_at,
        he.start_date,
        coalesce(he.start_date, c.effective_date) as first_work_date,
        c.created_at,
        c.timezone
    from {{ ref('stg_deel_public__contract') }} as c
        left join {{ ref('stg_deel_public__hris_employments') }} as he
            on c.contract_oid = he.contract_oid

),

ic_milestones as (

    select
        contract_id,
        first_work_date,
        greatest(client_signed_at, worker_signed_at) as activated_at, -- latest date when both signatures are completed
        completed_at as deactivated_at,
        created_at
    from contracts
    where contract_type_main = 'ic'

),

eor_milestones as (

    select
        c.contract_id,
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
        -- for partner eors take actual_start_date and for the rest take the Deel countersignature date
        case
            when
                eors.is_affiliate = false
                and eors.is_deel = false
                and (actual_start_date < coalesce(c.completion_date, c.completed_at) or coalesce(c.completion_date, c.completed_at) is null)
                and c.client_signed_at is not null
                and c.worker_signed_at is not null
                then to_timestamp_ntz(actual_start_date)
            when eors.is_affiliate = true or eors.is_deel = true
                then empc.client_signed_at
        end as activated_at,
        -- for partner eors take completion_date or completed_at and for the rest take the completion_date
        case
            when
                eors.is_affiliate = false
                and eors.is_deel = false
                and (actual_start_date < coalesce(c.completion_date, c.completed_at) or coalesce(c.completion_date, c.completed_at) is null)
                and c.client_signed_at is not null
                and c.worker_signed_at is not null
                and coalesce(c.completion_date, c.completed_at) <= current_timestamp()
                then coalesce(c.completion_date, c.completed_at)
            when
                c.completion_date <= current_timestamp()
                and (eors.is_affiliate = true or eors.is_deel = true)
                then c.completion_date
        end as deactivated_at,
        c.created_at
    from contracts as c
        left join {{ ref('stg_deel_public__eor_contracts') }} as bec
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
        c.start_date,
        c.first_work_date,
        min(pe.cycle_start_date) as activated_at,
        max(pe.cycle_end_date) as deactivated_at,
        c.created_at
    from contracts as c
        left join {{ ref('stg_deel_employment__employments') }} as e
            on c.contract_oid = e.contract_oid
        left join {{ ref('stg_deel_employment__employment_payroll_events') }} as epe
            on e.employment_id = epe.employment_id
        inner join {{ ref('stg_deel_employment__payroll_events') }} as pe
            on epe.payroll_event_id = pe.payroll_event_id
    where c.contract_type_main = 'gp'
    group by e.employment_id, c.contract_id, c.start_date, c.first_work_date, c.created_at

),

hris_and_cmod_milestones as (

    select
        contract_id,
        first_work_date,
        created_at as activated_at, -- activation date when contract is loaded to the HR platform
        to_timestamp_ntz(case when completed_at <= current_timestamp() then completed_at end) as deactivated_at,
        created_at
    from contracts
    where contract_type_main in ('hris', 'cmod')

),

peo_milestones as (

    select
        c.contract_id,
        coalesce(c.first_work_date, peo.peo_start_date) as first_work_date,
        to_timestamp_ntz(peo.activated_at) as activated_at,
        to_timestamp_ntz(peo.deactivated_at) as deactivated_at,
        c.created_at
    from contracts as c
        left join {{ ref('stg_deel_peo__peo_contracts') }} as peo
            on c.contract_id = peo.deel_contract_id


),

contract_union as (

    select
        contract_id,
        first_work_date,
        activated_at,
        deactivated_at,
        created_at
    from ic_milestones

    union all

    select
        contract_id,
        actual_start_date as first_work_date,
        activated_at,
        deactivated_at,
        created_at
    from eor_milestones

    union all

    select
        contract_id,
        first_work_date,
        activated_at,
        deactivated_at,
        created_at
    from gp_milestones

    union all

    select
        contract_id,
        first_work_date,
        activated_at,
        deactivated_at,
        created_at
    from hris_and_cmod_milestones

    union all

    select
        contract_id,
        first_work_date,
        activated_at,
        deactivated_at,
        created_at
    from peo_milestones

),

all_contract_milestones as (

    select
        *,
        t.termination_end_date,
        date(least_ignore_nulls(cu.created_at, cu.activated_at)) as custom_start_date,
        date(greatest_ignore_nulls(t.termination_end_date, coalesce(cu.deactivated_at, current_date()))) as custom_end_date
    from contract_union as cu
        left join {{ ref('int_terminations') }} as t
            on cu.contract_id = t.contract_id

),

date_spine as (

    select dateadd(month, seq4(), '2018-01-01 00:00:00') as month
    from table(generator(rowcount => 100))

),

activity_daily as (

    select
        d.month,
        c.contract_id
    from date_spine as d
        inner join contract_union as c
            on d.month between date_trunc(month, c.activated_at) and date_trunc(month, c.deactivated_at)

)

select *
from activity_daily
