-- rpt_general_ledger_churn.sql

{{ config(
    materialized = 'table',
    unique_key = 'payroll_event_external_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['daily']
) }}

with active_entities as (
    select distinct payroll_legal_entity_id
    from {{ ref('fact_payroll_entities_activity') }}
    where
        experience_type in ('GP')
        --just incase there is a delay in refresh at midnight
        and date = current_date - 1
),

payroll_packages as (
    select
        pp.payroll_event_external_id,
        pp.package_type,
        pp.uploaded_at,
        pc.payroll_legal_entity_id,
        pc.cycle_start_date,
        pc.cycle_end_date,
        pc.payroll_event_type,
        row_number() over (partition by pc.payroll_legal_entity_id order by pc.cycle_start_date desc) as rn_last_cycle
    from {{ ref('payroll_packages') }} as pp --TODO: some payroll cycle in payroll_package source has different dim for the same cycle. Need to fix in int model
        inner join {{ ref('fact_payroll_cycles') }} as pc
            on pp.payroll_event_external_id = pc.payroll_event_id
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

gl_documents as (
    select
        payroll_legal_entity_id,
        payroll_event_external_id,
        payroll_event_type,
        cycle_start_date,
        cycle_end_date,
        max(iff(package_type = 'gpGeneralLedger' or package_type = 'gpGeneralLedgerForMultipleCycles', uploaded_at, null)) as deel_gl_uploaded_at,
        count_if(package_type = 'generalLedger') as count_gl,
        count_if(package_type = 'gpGeneralLedger') as count_deel_gl,
        count_if(package_type = 'gpGeneralLedgerForMultipleCycles') as count_deel_gl_multiple_cycles
    from payroll_packages
    group by payroll_legal_entity_id, payroll_event_external_id, cycle_start_date, payroll_event_type, cycle_end_date
),

churn_gp_gl as (
    select
        gl_documents.payroll_legal_entity_id,
        gl_documents.payroll_event_external_id,
        gl_documents.payroll_event_type,
        gl_documents.cycle_start_date,
        gl_documents.cycle_end_date,
        gl_documents.deel_gl_uploaded_at,
        gl_documents.count_gl,
        gl_documents.count_deel_gl,
        gl_documents.count_deel_gl_multiple_cycles,
        first_gp_gl.first_deel_gl_cycle_start_date,
        gl_documents.payroll_event_external_id = first_gp_gl.first_deel_gl_cycle_id as is_first_cycle_with_deel_gl,
        case
            when first_gp_gl.first_deel_gl_cycle_start_date is null
                then 'entity_without_deel_gl'
            when gl_documents.count_gl > 0 and first_gp_gl.first_deel_gl_cycle_start_date > gl_documents.cycle_start_date
                then 'cycle_before_deel_gl'
            when
                gl_documents.count_gl > 0
                and (gl_documents.count_deel_gl = 0 and gl_documents.count_deel_gl_multiple_cycles = 0)
                and first_gp_gl.first_deel_gl_cycle_start_date <= gl_documents.cycle_start_date
                then 'cycle_churn_deel_gl'
            when gl_documents.count_deel_gl = 0 and gl_documents.count_deel_gl_multiple_cycles = 0 and gl_documents.count_gl = 0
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
        count_if(deel_gl_cycle_status = 'cycle_churn_deel_gl') as count_churns
    from churn_gp_gl
    group by payroll_legal_entity_id
),

final as (
    select
        -- IDs
        churn_gp_gl.payroll_event_external_id,
        active_entities.payroll_legal_entity_id,

        -- Strings
        churn_gp_gl.payroll_event_type,
        churn_gp_gl.deel_gl_cycle_status,

        -- Numerics
        -- Booleans
        churn_gp_gl.is_first_cycle_with_deel_gl,
        entity_has_churn.payroll_legal_entity_id is not null as is_entity_with_churn,
        last_cycle.payroll_event_external_id = churn_gp_gl.payroll_event_external_id as is_last_cycle_with_payroll_package,

        -- Dates
        churn_gp_gl.cycle_start_date,
        churn_gp_gl.cycle_end_date,
        churn_gp_gl.first_deel_gl_cycle_start_date,

        -- Timestamps
        gl_template.first_gl_template_created_at,
        churn_gp_gl.deel_gl_uploaded_at

    from active_entities
        inner join churn_gp_gl --TODO: some active entities does not have payroll package. Why?
            on active_entities.payroll_legal_entity_id = churn_gp_gl.payroll_legal_entity_id
        left join payroll_packages as last_cycle
            on
                active_entities.payroll_legal_entity_id = last_cycle.payroll_legal_entity_id
                and last_cycle.rn_last_cycle = 1
        left join gl_template
            on active_entities.payroll_legal_entity_id = gl_template.payroll_legal_entity_id
        left join entity_has_churn
            on
                active_entities.payroll_legal_entity_id = entity_has_churn.payroll_legal_entity_id
                and entity_has_churn.count_churns > 0
)

select *
from final
