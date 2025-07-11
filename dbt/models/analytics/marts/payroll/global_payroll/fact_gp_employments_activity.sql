-- fact_gp_employments_activity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['daily']
) }}

with paygroup_orgs as (
    select distinct adt.organization_id
    from {{ ref('product_admin_tags') }} as adt
    where adt.tag_name in ('paygroup', 'pay group customer')
),

int_contract_activity_daily as (
    select distinct
        cad.date as activity_date,
        cad.contract_oid,
        cad.contract_id as gp_contract_id,
        c.worker_profile_id as contractor_profile_id,
        c.effective_date as start_effective_date,
        c.organization_id,
        c.end_date,
        iff(pgo.organization_id is null, false, true) as is_pay_group
    from {{ ref('int_contract_activity_daily') }} as cad
        inner join {{ ref('int_contracts') }} as c
            on cad.contract_id = c.contract_id
        left join paygroup_orgs as pgo
            on c.organization_id = pgo.organization_id
    where
        cad.contract_type_main = 'gp'
        and cad.is_active_on_date
),

contract_joined_payroll_events as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['cad.activity_date', 'cad.contract_oid', 'pej.payroll_event_id']) }} as unique_key,
        cad.contract_oid,
        cad.gp_contract_id,
        ee.employment_id,
        cad.contractor_profile_id,
        ee.payroll_legal_entity_id,
        ee.payroll_organization_id,
        pej.payroll_event_id,
        pej.payroll_event_type,

        -- Booleans
        pej.payroll_event_type = 'PARALLEL' as is_parallel_payroll,
        cad.is_pay_group,
        coalesce(pej.employee_status = 'starter', false) as is_starter,

        -- Dates
        cad.activity_date,
        cad.end_date,

        -- Timestamps
        cad.start_effective_date
        -- String

    from int_contract_activity_daily as cad
        left join {{ ref('int_deel_employment_payroll_events_joined') }} as pej
            on
                cad.contract_oid = pej.contract_oid
                and cad.activity_date between pej.cycle_start_date and pej.cycle_end_date
        left join {{ ref('int_payroll_events') }} as pe
            on pej.payroll_event_id = pe.payroll_event_id
        left join {{ ref('int_deel_employment_enriched') }} as ee
            on cad.contract_oid = ee.contract_oid
),

monthly_dimensions as (
    select
        date_trunc('month', activity_date) as activity_month,
        contract_oid,
        boolor_agg(is_parallel_payroll) as has_parallel_payroll_in_month,
        boolor_agg(is_starter) as is_starter_contract_in_month,
        boolor_agg(payroll_event_id is not null) as has_payroll_event_in_month,
        boolor_agg(is_pay_group) as is_pay_group_in_month

    from contract_joined_payroll_events
    group by all
),

final as (
    select
        -- IDs
        cjpe.unique_key,
        cjpe.contract_oid,
        cjpe.gp_contract_id,
        cjpe.employment_id,
        cjpe.contractor_profile_id,
        cjpe.payroll_legal_entity_id,
        cjpe.payroll_organization_id,
        cjpe.payroll_event_id,
        cjpe.payroll_event_type,

        -- Booleans
        cjpe.is_parallel_payroll,

        -- Dates
        cjpe.activity_date,

        -- Timestamps
        cjpe.start_effective_date,

        -- String
        case
            when date_trunc('month', cjpe.end_date) = date_trunc('month', cjpe.activity_date)
                then 'terminated'
            when monthly.is_pay_group_in_month = true
                then 'pyg'
            when monthly.has_parallel_payroll_in_month = true
                then 'parallel_payroll'
            when monthly.is_starter_contract_in_month = true
                then 'starter'
            when monthly.has_payroll_event_in_month = false
                then 'no_payroll_event'
            else 'regular_payroll'
        end as monthly_contract_status

    from contract_joined_payroll_events as cjpe
        left join monthly_dimensions as monthly
            on
                cjpe.contract_oid = monthly.contract_oid
                and date_trunc('month', cjpe.activity_date) = monthly.activity_month
)

select *
from final
