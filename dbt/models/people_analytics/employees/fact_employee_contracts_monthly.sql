-- fact_employee_contracts_monthly

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'employees',
    tags = ['people'],
    )
}}

with terminations as (
    select ict.*
    from {{ ref('int_contract_terminations') }} as ict
        left join {{ ref('int_contracts') }} as ic
            on ic.contract_id = ict.contract_id
    where ic.organization_id = 3536
),

contracts_monthly as (
    select
        date_trunc(month, iac.date) as month,
        iac.contract_oid,
        iac.contract_id,
        iac.client_profile_id,
        iac.client_legal_entity_id,
        iac.contractor_profile_id,
        iac.organization_id,
        iac.contract_type_main,
        iac.contract_type_group,
        max(iac.activated_at) as activated_at,
        max(iac.deactivated_at) as deactivated_at,
        max(t.termination_end_date) as termination_end_date
    from {{ ref('int_all_contracts_activity') }} as iac
        left join terminations as t on t.contract_id = iac.contract_id
    where
        iac.organization_id = 3536
        and iac.is_active = true
    group by all
),

final as (
    select
        *,
        coalesce(termination_end_date is not null and date_trunc(month, termination_end_date) = month, false) as was_terminated_this_month
    from contracts_monthly
)

select *
from final
