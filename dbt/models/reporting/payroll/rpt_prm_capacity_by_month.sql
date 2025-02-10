-- rpt_prm_capacity_by_month.sql

{{ config(
   materialized = 'table',
   database = env_var('SNOWFLAKE_ANALYTICS_DB'),
   schema = 'payroll',
   tags = ['bi_daily']
) }}

with group_by_entity as (
    select
        date_trunc(month, cap.date) as month_date,
        cap.payroll_legal_entity_id,
        en.legal_entity_name,
        cap.contract_type_main,
        count(distinct cap.contract_oid) as count_contracts,
        count(distinct cap.admin_profile_id) as count_assigned_prm,
        count(distinct cap.contract_oid) / nullif(count(distinct cap.admin_profile_id), 0) as count_contracts_per_prm

    from {{ ref('fact_prm_capacity') }} as cap
        left join {{ ref('dim_legal_entity') }} as en
            on cap.payroll_legal_entity_id = en.legal_entity_id
    where
        1 = 1
        and cap.assignment_type = 'Entity Assignment'
    group by all
),

assignment_by_month as (
    select distinct
        date_trunc(month, cap.date) as month_date,
        cap.payroll_legal_entity_id,
        cap.contract_type_main,
        cap.admin_profile_id,
        cap.assigned_email,
        cap.assigned_full_name

    from {{ ref('fact_prm_capacity') }} as cap
    where cap.assignment_type = 'Entity Assignment'
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['a.month_date','a.admin_profile_id','a.contract_type_main']) }} as unique_key,
        a.month_date,
        a.admin_profile_id,
        a.assigned_email,
        a.assigned_full_name,
        a.contract_type_main,
        count(distinct a.payroll_legal_entity_id) as count_entities,
        sum(g.count_contracts_per_prm) as total_contracts_per_prm


    from assignment_by_month as a
        left join group_by_entity as g
            on
                a.payroll_legal_entity_id = g.payroll_legal_entity_id
                and a.month_date = g.month_date
    group by all
)

select *
from final
