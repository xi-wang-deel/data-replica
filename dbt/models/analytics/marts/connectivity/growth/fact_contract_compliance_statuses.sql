-- fact_contract_compliance_statuses.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product_growth',
    tags = ['bi_daily']
) }}

with contract_compliance_statuses as (

    select
        compliance_status_id,
        contract_id,
        compliance_status,
        compliance_status_created_at,
        compliance_status_updated_at
    from {{ ref('stg_deel_public__contract_overall_compliance_statuses') }}

),

contracts as (

    select
        contract_id,
        hris_profile_id,
        organization_id,
        contract_type_main,
        contract_type,
        company_name as organization_name,
        is_active_now as is_contract_active_now,
        csm_name,
        worker_name
    from {{ ref('int_contracts') }}
    where organization_id is not null /* excluding contracts with no organization_id */

),

worker_assessments as ( /* last completed worker assessments */

    select
        misclassification_assessment_id,
        hris_profile_id,
        lower(misclassification_assessment_result) as worker_assessment_result,
        updated_at as worker_assessment_updated_at
    from {{ ref('stg_deel_public__worker_misclassification_assessments') }}
    where lower(assessment_status) = 'completed'
    qualify row_number() over (partition by hris_profile_id order by updated_at desc) = 1

),

final as (

    select
        contract_compliance_statuses.compliance_status_id,
        contract_compliance_statuses.contract_id,
        contracts.organization_id,
        contracts.hris_profile_id,
        worker_assessments.misclassification_assessment_id,

        contract_compliance_statuses.compliance_status,
        contracts.contract_type_main,
        contracts.contract_type,
        contracts.organization_name,
        contracts.csm_name,
        contracts.worker_name,
        worker_assessments.worker_assessment_result,

        contracts.is_contract_active_now,
        iff(worker_assessments.misclassification_assessment_id is not null, true, false) as has_worker_assessment,

        contract_compliance_statuses.compliance_status_created_at,
        contract_compliance_statuses.compliance_status_updated_at,
        worker_assessments.worker_assessment_updated_at

    from contract_compliance_statuses
        inner join contracts on contract_compliance_statuses.contract_id = contracts.contract_id
        left join worker_assessments on contracts.hris_profile_id = worker_assessments.hris_profile_id

)

select *
from final
