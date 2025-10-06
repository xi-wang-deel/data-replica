-- rpt_general_ledger_churn.sql

{{ config(
    materialized = 'table',
    unique_key = 'payroll_event_external_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['daily']
) }}

with gp_cycles as (
    select
        pc.payroll_legal_entity_id,
        le.legal_entity_name,
        pc.payroll_event_id,
        le.organization_id,
        o.name as organization_name,
        o.csm,
        o.csm_email,
        pc.payroll_event_type,
        pc.cycle_start_date,
        pc.cycle_end_date
    from {{ ref('fact_payroll_cycles') }} as pc
        inner join {{ ref('dim_legal_entity') }} as le
            on pc.payroll_legal_entity_id = le.legal_entity_id
        left join {{ ref('dim_organization') }} as o
            on le.organization_id = o.organization_id
    where
        pc.experience_type in ('GP')
        and pc.cycle_start_date <= current_date
        and pc.payroll_event_type != 'HISTORICAL'
        and le.organization_id != '3536' --remove DEEL HQ org
),

payroll_packages as (
    select
        pp.payroll_event_external_id,
        pp.package_type,
        cd.document_type_label,
        pp.uploaded_at,
        pc.payroll_legal_entity_id,
        pc.cycle_start_date,
        row_number() over (partition by pc.payroll_legal_entity_id order by pc.cycle_start_date desc) as rn_last_cycle
    from {{ ref('payroll_packages') }} as pp --TODO: some payroll cycle in payroll_package source has different dim for the same cycle. Need to fix in int model
        inner join {{ ref('fact_payroll_cycles') }} as pc
            on pp.payroll_event_external_id = pc.payroll_event_id
        left join {{ ref('fact_gp_customer_deliverables') }} as cd
            on
                pp.customer_deliverable_id = cd.customer_deliverable_id
                and pp.legal_entity_id = cd.legal_entity_id
),

gl_template as (
    select
        payroll_legal_entity_id,
        min(created_at) as first_gl_template_created_at
    from {{ ref('stg_deel_employment__global_ledger_report_templates') }}
    where deleted_at is null
    group by payroll_legal_entity_id
),

first_gp_gl as (
    select
        payroll_legal_entity_id,
        payroll_event_external_id as first_deel_gl_cycle_id,
        cycle_start_date as first_deel_gl_cycle_start_date
    from payroll_packages
    where package_type in ('gpGeneralLedger', 'gpGeneralLedgerForMultipleCycles')
    qualify row_number() over (partition by payroll_legal_entity_id order by cycle_start_date) = 1
),

last_gp_gl as (
    select
        payroll_legal_entity_id,
        payroll_event_external_id as last_deel_gl_cycle_id,
        cycle_start_date as last_deel_gl_cycle_start_date
    from payroll_packages
    where package_type in ('gpGeneralLedger', 'gpGeneralLedgerForMultipleCycles')
    qualify row_number() over (partition by payroll_legal_entity_id order by cycle_start_date desc) = 1
),

gl_documents as (
    select
        payroll_legal_entity_id,
        payroll_event_external_id,
        cycle_start_date,
        max(iff(package_type = 'gpGeneralLedger' or package_type = 'gpGeneralLedgerForMultipleCycles', uploaded_at, null)) as deel_gl_uploaded_at,
        count_if(package_type = 'generalLedger') as count_gl,
        count_if(document_type_label = 'General ledger') as count_gl_customer_deliverable,
        count_if(package_type = 'gpGeneralLedger') as count_deel_gl,
        count_if(package_type = 'gpGeneralLedgerForMultipleCycles') as count_deel_gl_multiple_cycles
    from payroll_packages
    group by payroll_legal_entity_id, payroll_event_external_id, cycle_start_date
),

churn_gp_gl as (
    select
        gl_documents.payroll_legal_entity_id,
        gl_documents.payroll_event_external_id,
        gl_documents.cycle_start_date,
        gl_documents.deel_gl_uploaded_at,
        gl_documents.count_gl,
        gl_documents.count_gl_customer_deliverable,
        gl_documents.count_deel_gl,
        gl_documents.count_deel_gl_multiple_cycles,
        first_gp_gl.first_deel_gl_cycle_start_date,
        gl_documents.payroll_event_external_id = first_gp_gl.first_deel_gl_cycle_id as is_first_cycle_with_deel_gl,
        case
            when first_gp_gl.first_deel_gl_cycle_start_date is null
                then 'cycle_before_deel_gl'
            when
                (gl_documents.count_gl > 0 or gl_documents.count_gl_customer_deliverable > 0)
                and first_gp_gl.first_deel_gl_cycle_start_date > gl_documents.cycle_start_date
                then 'cycle_before_deel_gl'
            when
                (gl_documents.count_gl > 0 or gl_documents.count_gl_customer_deliverable > 0)
                and (gl_documents.count_deel_gl = 0 and gl_documents.count_deel_gl_multiple_cycles = 0)
                and first_gp_gl.first_deel_gl_cycle_start_date <= gl_documents.cycle_start_date
                then 'cycle_churn_deel_gl'
            when
                gl_documents.count_deel_gl = 0
                and gl_documents.count_deel_gl_multiple_cycles = 0
                and gl_documents.count_gl = 0
                and gl_documents.count_gl_customer_deliverable = 0
                then 'cycle_without_any_gl_package_type'
            else 'cycle_with_deel_gl'
        end as deel_gl_cycle_status
    from gl_documents
        left join first_gp_gl
            on gl_documents.payroll_legal_entity_id = first_gp_gl.payroll_legal_entity_id
),

entity_has_churn as (
    select
        payroll_legal_entity_id,
        count_if(deel_gl_cycle_status = 'cycle_churn_deel_gl') as count_cycle_churn
    from churn_gp_gl
    group by payroll_legal_entity_id
),

active_gp_contracts as (
    select
        payroll_legal_entity_id,
        count(contract_oid) as current_active_contracts
    from {{ ref('fact_gp_employments_activity') }}
    where activity_date = current_date - 1
    group by payroll_legal_entity_id
),

final as (
    select
        -- IDs
        gp_cycles.payroll_event_id,
        gp_cycles.payroll_legal_entity_id,
        gp_cycles.organization_id,
        last_gp_gl.last_deel_gl_cycle_id,

        -- Strings
        gp_cycles.legal_entity_name,
        gp_cycles.organization_name,
        gp_cycles.csm,
        gp_cycles.csm_email,
        gp_cycles.payroll_event_type,
        coalesce(churn_gp_gl.deel_gl_cycle_status, 'cycle_without_any_payroll_package') as deel_gl_cycle_status,

        -- Numerics
        coalesce(active_gp_contracts.current_active_contracts, 0) as current_active_contracts,
        coalesce(datediff(month, last_gp_gl.last_deel_gl_cycle_start_date, current_date), 0) as months_since_last_deel_gl,
        coalesce(datediff(month, gl_template.first_gl_template_created_at, current_date), 0) as months_since_first_gl_template_creation,

        -- Booleans
        coalesce(churn_gp_gl.is_first_cycle_with_deel_gl, false) as is_first_cycle_with_deel_gl,
        entity_has_churn.payroll_legal_entity_id is not null as is_entity_with_churn,
        coalesce(last_cycle.payroll_event_external_id = gp_cycles.payroll_event_id, false) as is_last_cycle_with_payroll_package,

        -- Dates
        gp_cycles.cycle_start_date,
        gp_cycles.cycle_end_date,
        first_gp_gl.first_deel_gl_cycle_start_date,
        last_gp_gl.last_deel_gl_cycle_start_date,

        -- Timestamps
        gl_template.first_gl_template_created_at,
        churn_gp_gl.deel_gl_uploaded_at

    from gp_cycles
        left join churn_gp_gl --TODO: some active entities does not have payroll package. Why?
            on gp_cycles.payroll_event_id = churn_gp_gl.payroll_event_external_id
        left join payroll_packages as last_cycle
            on
                gp_cycles.payroll_legal_entity_id = last_cycle.payroll_legal_entity_id
                and last_cycle.rn_last_cycle = 1
        left join gl_template
            on gp_cycles.payroll_legal_entity_id = gl_template.payroll_legal_entity_id
        left join entity_has_churn
            on
                gp_cycles.payroll_legal_entity_id = entity_has_churn.payroll_legal_entity_id
                and entity_has_churn.count_cycle_churn > 0
        left join active_gp_contracts
            on gp_cycles.payroll_legal_entity_id = active_gp_contracts.payroll_legal_entity_id
        left join first_gp_gl
            on gp_cycles.payroll_legal_entity_id = first_gp_gl.payroll_legal_entity_id
        left join last_gp_gl
            on gp_cycles.payroll_legal_entity_id = last_gp_gl.payroll_legal_entity_id
)

select *
from final
