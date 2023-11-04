-- dim_gp_smoke_test_logs.sql

{{ config(
    materialized = 'incremental',
    on_schema_change = 'append_new_columns',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    tags = ['daily'],
    persist_docs={"relation": true, "columns": true}
) }}

with employment_base as ( -- this cte creates the base employment table for smoke test cte's
    select distinct
        c.contract_id,
        e.contract_oid,
        org.organization_id,
        e.gp_contract_id,
        p.profile_id,
        emp.employee_id,
        e.employment_id,
        u.user_id,
        e.employee_number,
        e.employment_status,
        e.employement_state as employment_state,
        lower(coalesce(htd.state, 'not_terminated_yet')) as termination_state,
        e.email as work_email,
        emp.first_name,
        emp.last_name,
        emp.preferred_name,
        emp.birth_date as dob,
        c.status as contract_status,
        et.start_date as employee_start_date,
        org.name as org_name,
        le.legal_entity_name,
        le.country_code,
        le.payment_method,
        p.profile_id is not null as is_invite_sent,
        intg.integration_id is not null as has_external_hris_integration
    from {{ ref('stg_deel_employment__employments') }} as e
        inner join {{ ref('stg_deel_employment__employees') }} as emp
            on e.employee_id = emp.employee_id
        inner join {{ ref('stg_deel_employment__employment_terms') }} as et
            on
                e.employment_id = et.employment_id
                and et.status = 'ACTIVE'
        inner join {{ ref('stg_deel_public__contract') }} as c
            on e.gp_contract_id = c.contract_id
        left join {{ ref('stg_deel_public__profile') }} as p
            on
                emp.employee_id = p.employee_external_id
                and p.profile_type = 'direct_employee'
        left join {{ ref('stg_deel_public__users') }} as u
            on p.user_id = u.user_id
        inner join {{ ref('dim_legal_entity') }} as le
            on e.payroll_legal_entity_id = le.legal_entity_id
        inner join {{ ref('dim_organization') }} as org
            on le.organization_id = org.organization_id
        left join {{ ref('stg_deel_hr__integrations') }} as intg
            on
                org.organization_id = intg.organization_id
                and intg.type in ('bamboohr', 'hibob', 'workday')
        left join {{ ref('stg_deel_public__hris_termination_details') }} as htd
            on e.gp_contract_id = htd.contract_id
    where
        e.gp_contract_id is not null
        and c.contract_type = 'global_payroll'
        and org.name not like '%Change.org%'
        and org.name not like '%Coinbase%'
        and org.name not like '%Deel EOR%'
        and org.name not like '%MCD Global Franchising Limited%'
        and org.name not like '%Embedded Payroll Test%'
        and org.name not like '%Antler%'
        and org.name != 'AbcSG'
        and org.name != 'Test Org for Internal Payroll'
        and e.employment_status = 'ACTIVE'
),

g2n_with_no_user as ( -- this cte finds employees on g2n without a user record
    select distinct
        'g2n_with_no_user' as smoke_test_type,
        e.employee_id,
        e.contract_oid,
        e.employee_number,
        e.employment_status,
        e.employment_state,
        e.work_email,
        e.first_name,
        e.last_name,
        e.preferred_name,
        e.dob,
        e.contract_status,
        e.termination_state,
        e.employee_start_date,
        e.org_name,
        e.legal_entity_name,
        e.country_code,
        e.payment_method,
        e.is_invite_sent,
        e.has_external_hris_integration,
        null as net_pay,
        null as employment_payroll_cycle_start_date,
        null as employment_payroll_cycle_end_date,
        null as cycle_start_date,
        null as cycle_end_date,
        null as count_gp_contract_id,
        null as contract_oid_list
    from employment_base as e
        inner join {{ ref('stg_deel_public__g2n_report_items') }} as g2n
            on e.gp_contract_id = g2n.contract_id
        inner join {{ ref('stg_deel_public__g2n_report') }} as g2
            on g2n.g2n_report_id = g2.g2n_report_id
    where
        (e.profile_id is null or (e.profile_id is not null and e.user_id is null))
        and g2n.net_pay::string is not null
        and g2.deleted_at is null
        and e.termination_state != 'CONFIRMED'
),

g2n_with_no_bank_details as ( -- this cte finds employees on g2n w/o bank details
    select
        'g2n_with_no_bank_details' as smoke_test_type,
        e.employee_id,
        e.contract_oid,
        e.employee_number,
        e.employment_status,
        e.employment_state,
        e.work_email,
        e.first_name,
        e.last_name,
        e.preferred_name,
        e.dob,
        e.contract_status,
        e.termination_state,
        e.employee_start_date,
        e.org_name,
        e.legal_entity_name,
        e.country_code,
        e.payment_method,
        e.is_invite_sent,
        e.has_external_hris_integration,
        g2n.net_pay::string as net_pay,
        null as employment_payroll_cycle_start_date,
        null as employment_payroll_cycle_end_date,
        pe2.cycle_start_date,
        pe2.cycle_end_date,
        null as count_gp_contract_id,
        null as contract_oid_list
    from employment_base as e
        inner join {{ ref('stg_deel_public__g2n_report_items') }} as g2n
            on e.gp_contract_id = g2n.contract_id
        inner join {{ ref('stg_deel_public__g2n_report') }} as g2
            on g2n.g2n_report_id = g2.g2n_report_id
        left join {{ ref('stg_deel_payments__method') }} as pm
            on
                e.contract_oid = pm.client_ref
                and pm.client_type in ('GP_V1', 'GP_V2')
        inner join {{ ref('stg_deel_employment__payroll_events') }} as pe2
            on g2.payroll_event_external_id = pe2.payroll_event_id
    where
        pm.payment_method_id is null
        and g2n.net_pay::string is not null
        and g2.deleted_at is null
        and e.payment_method = 'DEEL'
        and date_trunc('month', pe2.cycle_start_date) = date_trunc('month', current_date)
        and e.employee_start_date <= pe2.cycle_end_date
    qualify row_number() over (partition by e.contract_oid order by pe2.cycle_start_date desc) = 1
),

employees_on_g2n_in_onboarding as ( -- this cte finds employees on a g2n still in onboarding status
    select
        'employees_on_g2n_in_onboarding' as smoke_test_type,
        e.employee_id,
        e.contract_oid,
        e.employee_number,
        e.employment_status,
        e.employment_state,
        e.work_email,
        e.first_name,
        e.last_name,
        e.preferred_name,
        e.dob,
        e.contract_status,
        e.termination_state,
        e.employee_start_date,
        e.org_name,
        e.legal_entity_name,
        e.country_code,
        e.payment_method,
        e.is_invite_sent,
        e.has_external_hris_integration,
        g2n.net_pay::string as net_pay,
        pe.cycle_start_date as employment_payroll_cycle_start_date,
        pe.cycle_end_date as employment_payroll_cycle_end_date,
        pe2.cycle_start_date,
        pe2.cycle_end_date,
        null as count_gp_contract_id,
        null as contract_oid_list
    from employment_base as e
        inner join {{ ref('stg_deel_public__g2n_report_items') }} as g2n
            on e.gp_contract_id = g2n.contract_id
        inner join {{ ref('stg_deel_public__g2n_report') }} as g2
            on g2n.g2n_report_id = g2.g2n_report_id
        inner join {{ ref('stg_deel_employment__payroll_events') }} as pe2
            on g2.payroll_event_external_id = pe2.payroll_event_id
        left join {{ ref('stg_deel_employment__employment_payroll_events') }} as epe
            on e.employment_id = epe.employment_id
        left join {{ ref('stg_deel_employment__payroll_events') }} as pe
            on epe.payroll_event_id = pe.payroll_event_id
    where
        e.contract_status = 'onboarding'
        and g2.deleted_at is null
    qualify row_number() over (partition by e.contract_oid order by pe.cycle_start_date desc) = 1
),

employee_onboarded_missing_bank_details as ( -- this cte finds onboarded employees w/o bank details
    select distinct
        'employee_onboarded_missing_bank_details' as smoke_test_type,
        e.employee_id,
        e.contract_oid,
        e.employee_number,
        e.employment_status,
        e.employment_state,
        e.work_email,
        e.first_name,
        e.last_name,
        e.preferred_name,
        e.dob,
        e.contract_status,
        e.termination_state,
        e.employee_start_date,
        e.org_name,
        e.legal_entity_name,
        e.country_code,
        e.payment_method,
        e.is_invite_sent,
        e.has_external_hris_integration,
        null as net_pay,
        null as employment_payroll_cycle_start_date,
        null as employment_payroll_cycle_end_date,
        null as cycle_start_date,
        null as cycle_end_date,
        null as count_gp_contract_id,
        null as contract_oid_list
    from employment_base as e
        left join {{ ref('stg_deel_payments__method') }} as pm
            on
                e.contract_oid = pm.client_ref
                and pm.is_active_version = true
    where
        e.contract_status != 'onboarding'
        and pm.payment_method_id is null
        and e.termination_state != 'CONFIRMED'
),

base_employees_with_duplicate_contracts as ( -- this cte identifies duplicated employees by employee name
    select distinct
        row_number() over (partition by e1.employee_id, org.organization_id order by e2.employee_id desc) as row_num,
        e1.employee_id as id_a,
        e2.employee_id as id_b,
        concat(e1.first_name, ' ', e1.last_name) as name_a,
        concat(e2.first_name, ' ', e2.last_name) as name_b,
        emp.contract_oid
    from {{ ref('stg_deel_employment__employees') }} as e1
        left join {{ ref('stg_deel_employment__employees') }} as e2
            on concat(e1.first_name, ' ', e1.last_name) = concat(e2.first_name, ' ', e2.last_name)
        left join {{ ref('stg_deel_employment__employments') }} as emp
            on e1.employee_id = emp.employee_id
        left join {{ ref('stg_deel_public__contract') }} as c2
            on emp.gp_contract_id = c2.contract_id
        left join {{ ref('stg_deel_public__legal_entities') }} as le
            on emp.payroll_legal_entity_id = le.legal_entity_id
        left join {{ ref('base_organization') }} as org
            on le.organization_id = org.organization_id
    where
        e1.preferred_name is not null
        and e2.preferred_name is not null
        and (e1.first_name is not null and e1.last_name is not null)
        and (e2.first_name is not null and e2.last_name is not null)
),

final_employees_with_duplicate_contracts as ( -- this cte aggregates duplicates to employee_id granularity and creates a object of contract_oids
    select
        'employees_with_duplicate_contracts' as smoke_test_type,
        e.employee_id,
        null as contract_oid,
        e.employee_number,
        null as employment_status,
        null as employment_state,
        null as work_email,
        e.first_name,
        e.last_name,
        e.preferred_name,
        null as dob,
        null as contract_status,
        null as termination_state,
        null as employee_start_date,
        e.org_name,
        null as legal_entity_name,
        null as country_code,
        null as payment_method,
        null as is_invite_sent,
        null as has_external_hris_integration,
        null as net_pay,
        null as employment_payroll_cycle_start_date,
        null as employment_payroll_cycle_end_date,
        null as cycle_start_date,
        null as cycle_end_date,
        count(distinct b.contract_oid) as count_gp_contract_id,
        listagg(distinct b.contract_oid, ', ') within group (order by b.contract_oid) as contract_oid_list
    from base_employees_with_duplicate_contracts as b
        left join employment_base as e
            on b.id_a = e.employee_id
    group by all -- noqa
    having count(distinct b.contract_oid) > 1 and count(distinct b.contract_oid) < 10
),

final as ( -- unions everything together
    select *
    from g2n_with_no_user

    union all

    select *
    from g2n_with_no_bank_details

    union all

    select *
    from employees_on_g2n_in_onboarding

    union all

    select *
    from employee_onboarded_missing_bank_details

    union all

    select *
    from final_employees_with_duplicate_contracts
)

select
    {{ dbt_utils.surrogate_key(['current_timestamp()','smoke_test_type', 'employee_id', 'contract_oid', 'employee_number']) }} as unique_key,
    current_timestamp() as smoke_test_at,
    *
from final
{% if is_incremental() %}
    where date_trunc(day, smoke_test_at) not in (select distinct date_trunc(day, smoke_test_at) from {{ this }})
{% endif %}
