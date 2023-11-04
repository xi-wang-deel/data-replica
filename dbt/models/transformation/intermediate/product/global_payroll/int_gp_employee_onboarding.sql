-- int_gp_employee_onboarding.sql

{{
  config(
    materialized = 'table',
    unique_key = 'employment_id',
    schema = 'product',
    tags = ['hourly']
  )
}}

with gp_employments as (
    select
        c.contract_id,
        c.created_at,
        gp.*
    from
        {{ ref('int_gp_employments_enriched') }} as gp
        left join {{ ref('stg_deel_public__contract') }} as c
            on gp.contract_oid = c.contract_oid
),

gp_employees_via_integration as (
    select distinct
        r.data['deel']['contractId']::string as contract_id,
        r.data['deel']['oid']::string as contract_oid,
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
        and r.is_synced = true
),

gp_employees_mass_upload_ranking as (
    select
        employment_id,
        payroll_legal_entity_id,
        row_number() over (partition by payroll_legal_entity_id, date_trunc(minute, created_at) order by created_at) as employee_upload_window_num
    from gp_employments
),

get_max_window_for_mass_upload_flag as (
    select
        payroll_legal_entity_id,
        max(employee_upload_window_num) as max_window
    from gp_employees_mass_upload_ranking
    group by 1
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
        e.status = 'DONE'
        and e.eor_contract_id is null
        and e.name in ('compliance_docs', 'additional_details', 'bank_details')
    group by 1
),

final as (
    select
        gp.employment_id,
        gp.contract_oid,

        -- Integration Fields
        coalesce(gpi.contract_oid is not null, false) as was_created_via_integration,
        gpi.integration_type,

        -- Mass Upload Field
        coalesce(gpm.employment_id is not null, false) as was_created_via_mass_upload,

        -- Employee Onboarding Timestamps
        ost.compliance_docs_completed_at,
        ost.additional_details_completed_at,
        ost.bank_details_completed_at

    from
        gp_employments as gp
        left join gp_employees_via_integration as gpi
            on gp.contract_oid = gpi.contract_oid
        left join gp_employees_via_mass_upload_flag as gpm
            on
                gp.employment_id = gpm.employment_id
                and coalesce(gpi.contract_oid is not null, false) != true
        left join onboarding_step_timestamps as ost
            on gp.contract_id = ost.contract_id
)

select *
from final
