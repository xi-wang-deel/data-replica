-- int_gp_employee_onboarding.sql

{{
  config(
    materialized = 'table',
    unique_key = 'employment_id',
    schema = 'payroll',
    tags = ['hourly']
  )
}}

with gp_employments as (
    select
        c.created_at as contract_created_at,
        gp.*
    from
        {{ ref('int_deel_employment_enriched') }} as gp
        left join {{ ref('stg_deel_public__contract') }} as c
            on gp.contract_oid = c.contract_oid
    where gp.contract_type_main = 'gp'
),

gp_user_dimensions as (
    select
        gp.employment_id,
        min(u.created_at) as user_created_at
    from gp_employments as gp
        left join {{ ref('stg_deel_public__profile') }} as p
            on
                gp.employee_id = p.employee_external_id
                and p.profile_type = 'direct_employee'
        left join {{ ref('stg_deel_public__users') }} as u
            on p.user_id = u.user_id
    group by gp.employment_id
),

gp_employees_via_integration as (
    select distinct
        r.data['deel']['contractId']::string as contract_id,
        i.type as integration_type
    from {{ ref('stg_deel_hr__resources') }} as r
        inner join {{ ref('stg_deel_hr__integrations') }} as i
            on r.integration_id = i.integration_id
        left join {{ ref('stg_deel_public__organizations') }} as o
            on i.organization_id = o.organization_id
    where
        r.type = 'gp_employee'
        and i.type in ('hibob', 'bamboohr', 'ukg', 'workday')
        and i.status = 'ready'
        and i.deleted_at is null
        and r.is_synced = true
),

gp_employees_mass_upload_ranking as (
    select
        employment_id,
        payroll_legal_entity_id,
        row_number()
            over (partition by payroll_legal_entity_id, date_trunc(minute, contract_created_at) order by contract_created_at)
            as employee_upload_window_num
    from gp_employments
),

get_max_window_for_mass_upload_flag as (
    select
        payroll_legal_entity_id,
        max(employee_upload_window_num) as max_window
    from gp_employees_mass_upload_ranking
    group by payroll_legal_entity_id
),

gp_employees_via_mass_upload_flag as (
    select distinct gpem.employment_id
    from
        gp_employees_mass_upload_ranking as gpem
        inner join get_max_window_for_mass_upload_flag as max_window
            on gpem.payroll_legal_entity_id = max_window.payroll_legal_entity_id
    where max_window.max_window > 5
),

onboarding_step_timestamps as (
    select
        e.contract_id,
        max(case when e.name = 'compliance_docs' then e.updated_at end) as compliance_docs_completed_at,
        max(case when e.name = 'additional_details' then e.updated_at end) as additional_details_completed_at,
        max(case when e.name = 'bank_details' then e.updated_at end) as bank_details_completed_at
    from
        {{ ref('stg_deel_public__employee_onboarding_steps') }} as e
        inner join gp_employments as gp
            on e.contract_id = gp.contract_id
    where
        e.status = 'done'
        and e.eor_contract_id is null
        and e.name in ('compliance_docs', 'additional_details', 'bank_details')
    group by e.contract_id
),

final as (
    select
        gp.employment_id,
        gp.contract_id,
        gp.contract_oid,

        -- Onboarding Method Fields
        case
            when gpi.contract_id is not null then 'integration'
            when gpm.employment_id is not null then 'mass_upload'
            else 'manual'
        end as onboarding_method,
        gpi.integration_type,
        coalesce(gpi.contract_id is not null, false) as was_created_via_integration,
        coalesce(gpm.employment_id is not null, false) as was_created_via_mass_upload,

        -- Employee Onboarding Timestamps
        ost.compliance_docs_completed_at,
        ost.additional_details_completed_at,
        ost.bank_details_completed_at,

        -- Other Timestamps
        gp.contract_created_at,
        user.user_created_at

    from
        gp_employments as gp
        left join gp_employees_via_integration as gpi
            on gp.contract_id = gpi.contract_id
        left join gp_employees_via_mass_upload_flag as gpm
            on
                gp.employment_id = gpm.employment_id
                and coalesce(gpi.contract_id is not null, false) != true
        left join onboarding_step_timestamps as ost
            on gp.contract_id = ost.contract_id
        left join gp_user_dimensions as user
            on gp.employment_id = user.employment_id
)

select *
from final
