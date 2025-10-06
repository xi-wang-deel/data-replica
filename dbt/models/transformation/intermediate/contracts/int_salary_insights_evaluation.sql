-- int_salary_insights_evaluation.sql

{{ config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly']
) }}

with contract_country_mapping_joined as (
    select
        contract_id,
        contract_country,
        contract_state,
        client_legal_entity_id,
        contract_owning_legal_entity_id,
        client_legal_entity_country,
        contract_owning_legal_entity_country,
        worker_citizen_country,
        worker_residential_country,
        worker_tax_residence_country
    from {{ ref('int_contract_country_mapping') }}
),


employment_terms_joined as (
    select
        contract_id,
        contract_oid,
        job_title_clean,
        seniority_level_clean,
        job_title_clean_grouped,
        compensation_currency,
        compensation_scale,
        compensation_rate,
        compensation_rate_usd,
        annualized_compensation_estimated,
        annualized_compensation_estimated_usd,
        annualized_earnings,
        annualized_earnings_usd,
        coalesce(annualized_compensation_estimated_usd, annualized_earnings_usd) as salary_usd,
        payment_cycle_scale,
        employment_term_effective_date,
        job_title,
        is_hourly_compensation
    from {{ ref('int_employment_terms') }}
    where is_active_employment_term
),

contract_milestones_joined as (
    select
        contract_oid,
        created_at,
        activated_at,
        deactivated_at,
        first_work_date,
        expected_end_date,
        actual_end_date,
        end_date,
        invitation_date,
        sign_up_date,
        additional_docs_submitted_date,
        compliance_docs_submitted_date,
        bank_details_completed_date,
        worker_signed_at,
        client_signed_at,
        is_active_now
    from {{ ref('int_contract_milestone_dates') }}
),

final as (
    select
        et.contract_id,
        1 - abs(et.salary_usd - s.median) / nullif(s.median, 0) as salary_insight_evaluation_score,
        case
          when salary_insight_evaluation_score is null then null
          when salary_insight_evaluation_score >= 0.7 then true
          else false
        end as is_salary_insight_match,

        case
          when salary_insight_evaluation_score is null then null
          when salary_insight_evaluation_score >= 0.9 then 'high'
          when salary_insight_evaluation_score >= 0.7 then 'medium'
          when salary_insight_evaluation_score >= 0.5 then 'medium_low'
          else 'low'
        end as confidence,
    from employment_terms_joined et
    left join contract_country_mapping_joined ccm
        on et.contract_id = ccm.contract_id
    left join contract_milestones_joined milestones
        on et.contract_oid = milestones.contract_oid
    left join {{ ref('stg_data_science_deel__salary_insights') }} s
        on lower(s.job_title) = lower(et.job_title_clean)
        and lower(s.country) = lower(ccm.contract_country)
        and lower(s.seniority_level) = lower(et.seniority_level_clean)
        and s.calculated_at <= milestones.created_at
        and date(milestones.created_at) >= '2025-04-01'
    qualify row_number() over (
        partition by et.contract_id
        order by s.calculated_at desc
    ) = 1
)

select *
from final
