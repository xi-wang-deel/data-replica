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
        gp.*
    from
        {{ ref('int_gp_employments_enriched') }} as gp
        left join {{ ref('stg_deel_public__contract') }} as c
            on c.contract_oid = gp.contract_oid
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
        on o.organization_id = i.organization_id
    where
        r._fivetran_deleted
        and r.type = 'GP_EMPLOYEE'
        and i.type in ('HIBOB', 'BAMBOOHR', 'UKG', 'WORKDAY')
        and i.status = 'READY'
        and r.is_synced = true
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
            on gp.contract_id = e.contract_id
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

        -- Employee Onboarding Timestamps
        ost.compliance_docs_completed_at,
        ost.additional_details_completed_at,
        ost.bank_details_completed_at

    from
        gp_employments as gp
        left join gp_employees_via_integration as gpi
            on gpi.contract_oid = gp.contract_oid
        left join onboarding_step_timestamps as ost
            on ost.contract_id = gp.contract_id
)

select *
from final
