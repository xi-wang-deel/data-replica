-- fact_prm_capacity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['daily']
) }}

with all_assignment as (
    select distinct
        'Entity Assignment' as assignment_type,
        en.pk,
        ac.date,
        en.is_month_last_day_or_now,
        ac.contract_type_main,
        em.country,
        em.payroll_legal_entity_id,
        en.assigned_email,
        en.admin_profile_id,
        en.assigned_full_name,
        ac.contract_oid

    from {{ ref('fact_contracts_activity') }} as ac
        left join {{ ref('dim_payroll_employments') }} as em
            on ac.contract_oid = em.contract_oid
        left join {{ ref('int_entity_assignments_activity') }} as en
            on
                em.payroll_legal_entity_id = en.legal_entity_id
                and ac.date = en.calendar_activity_date
    where
-- Only looking at GP and EOR contracts at this time
        ac.contract_type_main in ('gp', 'eor')
-- First date of the int_country_assignments_activity model
        and ac.date >= '2024-06-27'
-- Filter on active contracts only on the day of
        and ac.is_active_on_date = true
        and ac.is_usp_embedded_contract = false
-- Focused solely on PRM capacity, excluding all other roles
        and en.assigned_role = 'PRM'
    union all
    select distinct
        'Country Assignment' as assignment_type,
        ct.pk,
        ac.date,
        ct.is_month_last_day_or_now,
        ac.contract_type_main,
        em.country,
        em.payroll_legal_entity_id,
        ct.assigned_email,
        ct.admin_profile_id,
        ct.assigned_full_name,
        ac.contract_oid

    from {{ ref('fact_contracts_activity') }} as ac
        left join {{ ref('dim_payroll_employments') }} as em
            on ac.contract_oid = em.contract_oid
        left join {{ ref('int_country_assignments_activity') }} as ct
            on
                ac.contract_country = ct.country_code
                and ac.date = ct.calendar_activity_date
    where
-- Only looking at GP and EOR contracts at this time
        ac.contract_type_main in ('gp', 'eor')
-- First date of the int_country_assignments_activity model
        and ac.date >= '2024-06-27'
-- Filter on active contracts only on the day of
        and ac.is_active_on_date = true
        and ac.is_usp_embedded_contract = false
-- Focused solely on PRM capacity, excluding all other roles
        and ct.assigned_role = 'PRM'
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['assignment_type', 'pk', 'contract_oid', 'date']) }} as unique_key,
        assignment_type,
        date,
        is_month_last_day_or_now,
        contract_type_main,
        country,
        payroll_legal_entity_id,
        assigned_email,
        admin_profile_id,
        assigned_full_name,
        contract_oid

    from all_assignment

)

select *
from final
