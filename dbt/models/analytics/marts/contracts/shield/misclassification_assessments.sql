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

-- Get revenue per each contract
contract_revenue as (
    select
        contract_id::string as contract_id,
        count(distinct reporting_month) as unique_months_generating_revenue,
        sum(revenue_usd) as total_revenue,
        total_revenue / unique_months_generating_revenue as avg_monthly_revenue
    from {{ ref('int_contract_revenue_monthly') }}
    group by all
),

contract_upgrades as (  -- upgrades from IC with previous and new contract details

    select
        cm.hris_profile_id,
        cm.contract_type_group as previous_contract_group,
        cm.contract_type_main as previous_contract_type,
        cm.contract_type_group_next as new_contract_group,
        cm.contract_type_main_next as new_contract_type,
        cm.contract_type_main || ' -> ' || cm.contract_type_main_next as contract_change_path,
        cm.activated_at as previous_contract_start_date,
        cm.deactivated_at as previous_contract_end_date,
        cm.activated_at_next as new_contract_start_date,
        cm.deactivated_at_next as new_contract_end_date,
        cm.active_duration as previous_contract_active_days,
        cm.active_duration_next as new_contract_active_days,
        cr1.avg_monthly_revenue as previous_contract_mrr,
        cr2.avg_monthly_revenue as new_contract_mrr
    from {{ ref('int_contract_movements') }} as cm
        left join contract_revenue as cr1
            on cm.contract_id::string = cr1.contract_id
        left join contract_revenue as cr2
            on cm.contract_id_next::string = cr2.contract_id
    where
        cm.contract_type_main_next != 'ic'
        and cm.contract_type_main_next in ('eor', 'gp', 'peo', 'shielded ic')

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
        assessments.assessment_risk,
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
