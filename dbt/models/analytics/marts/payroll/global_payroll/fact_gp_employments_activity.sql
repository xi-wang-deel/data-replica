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

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['cad.activity_date', 'cad.contract_oid', 'pej.payroll_event_id']) }} as unique_key,
        cad.contract_oid,
        cad.gp_contract_id,
        ee.employment_id,
        cad.contractor_profile_id,
        pej.payroll_legal_entity_id,
        pej.payroll_event_id,
        pej.payroll_event_type,
        pe.payroll_organization_id,

        -- Booleans
        pej.payroll_event_type = 'PARALLEL' as is_parallel_payroll,
        cad.is_pay_group,
        coalesce(pej.employee_status = 'starter', false) as is_starter,
        coalesce(pej.payroll_event_id is null, false) as is_missing_payroll_event,
        max(is_parallel_payroll)
            over (partition by cad.contract_oid, date_trunc('month', cad.activity_date) order by cad.activity_date)
            as has_parallel_payroll_in_month,
        max(is_starter)
            over (partition by cad.contract_oid, date_trunc('month', cad.activity_date) order by cad.activity_date)
            as is_starter_contract_in_month,
        max(is_missing_payroll_event)
            over (partition by cad.contract_oid, date_trunc('month', cad.activity_date) order by cad.activity_date)
            as is_missing_payroll_event_in_month,
        max(cad.is_pay_group)
            over (partition by cad.contract_oid, date_trunc('month', cad.activity_date) order by cad.activity_date)
            as is_pay_group_in_month,

        -- Dates
        cad.activity_date,

        -- Timestamps
        cad.start_effective_date,

        -- String
        case
            when date_trunc('month', cad.end_date) = date_trunc('month', cad.activity_date)
                then 'terminated'
            when is_pay_group_in_month = true
                then 'pyg'
            when has_parallel_payroll_in_month = true
                then 'parallel_payroll'
            when is_starter_contract_in_month = true
                then 'starter'
            when is_missing_payroll_event_in_month = true
                then 'no_payroll_event'
            else 'regular_payroll'
        end as monthly_contract_status

    from int_contract_activity_daily as cad
        left join {{ ref('int_deel_employment_payroll_events_joined') }} as pej
            on
                cad.contract_oid = pej.contract_oid
                and cad.activity_date between pej.cycle_start_date and pej.cycle_end_date
        left join {{ ref('int_payroll_events') }} as pe
            on pej.payroll_event_id = pe.payroll_event_id
        left join {{ ref('int_deel_employment_enriched') }} as ee
            on cad.contract_oid = ee.contract_oid
)

select
    * exclude (
        is_pay_group,
        is_starter,
        is_missing_payroll_event,
        has_parallel_payroll_in_month,
        is_starter_contract_in_month,
        is_missing_payroll_event_in_month,
        is_pay_group_in_month
    )
from final
