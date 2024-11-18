-- misclassification_assessments.sql
{{
  config(
    materialized = 'table',
    unique_key = 'misclassification_assessment_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'shield',
    tags = ['daily']
  )
}}

with assessments as (

    select *
    from {{ ref('stg_deel_public__worker_misclassification_assessments') }}

),

contract_upgrades as (  -- upgrades from IC with previous and new contract details

    select
        hris_profile_id,
        contract_type_group as previous_contract_group,
        contract_type_main as previous_contract_type,
        contract_type_group_next as new_contract_group,
        contract_type_main_next as new_contract_type,
        contract_type_main || ' -> ' || contract_type_main_next as contract_change_path,
        activated_at as previous_contract_start_date,
        deactivated_at as previous_contract_end_date,
        activated_at_next as new_contract_start_date,
        deactivated_at_next as new_contract_end_date,
        active_duration as previous_contract_active_days,
        active_duration_next as new_contract_active_days,
        avg_monthly_revenue as previous_contract_mrr,
        avg_monthly_revenue_next as new_contract_mrr
    from {{ ref('int_contract_movements') }}
    where
        contract_type_main_next != 'ic'
        and contract_type_main_next in ('eor', 'gp', 'peo', 'shielded ic')

),

final as ( -- combines assessments with contract upgrades to calculate key metrics and timelines

    select
        -- Assessment details
        assessments.misclassification_assessment_id,
        assessments.public_id,
        assessments.hris_profile_id,
        assessments.organization_id,
        assessments.assessment_questionnaire_id,
        assessments.misclassification_assessment_result,
        assessments.assessment_status,
        assessments.assessment_version,
        assessments.ai_server_response,
        assessments.questionnaire_answers,
        assessments.created_at,
        assessments.updated_at,

        -- Contract details
        contracts.previous_contract_group,
        contracts.previous_contract_type,
        contracts.new_contract_group,
        contracts.new_contract_type,
        contracts.contract_change_path,
        contracts.previous_contract_start_date,
        contracts.previous_contract_end_date,
        contracts.new_contract_start_date,
        contracts.new_contract_end_date,
        contracts.previous_contract_active_days,
        contracts.new_contract_active_days,
        contracts.previous_contract_mrr,
        contracts.new_contract_mrr,

        -- Days between assessment and contract change
        timestampdiff('day', assessments.updated_at, coalesce(contracts.previous_contract_start_date, contracts.new_contract_start_date))
            as days_to_contract_change_from_assessment,

        -- Check if a contract upgrade occurred within 90 days of a completed assessment
        case
            when assessments.assessment_status = 'COMPLETED' and days_to_contract_change_from_assessment <= 90 then true
            when assessments.assessment_status = 'COMPLETED' and days_to_contract_change_from_assessment > 90 then false
        end as is_contract_upgraded_within_90_days

    from assessments
        left join contract_upgrades as contracts
            on
                assessments.hris_profile_id = contracts.hris_profile_id
                and assessments.assessment_status = 'COMPLETED'
                and assessments.updated_at between contracts.previous_contract_start_date and contracts.new_contract_start_date

)

select *
from final
