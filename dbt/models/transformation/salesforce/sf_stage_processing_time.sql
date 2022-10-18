{{ config(
    materialized = 'table',
    schema = 'salesforce',
    tags = ['salesforce']
  )
}}

with stage_dates as (
    select
        opportunity_id,
        min(iff(stage_name = 'Pre-Qualification', dbt_valid_from, null)) first_prequalification_date,
        max(iff(stage_name = 'Pre-Qualification', dbt_valid_to, null)) last_prequalification_date,
        min(iff(stage_name = 'Sales Qualified', dbt_valid_from, null)) first_salesqualified_date,
        max(iff(stage_name = 'Sales Qualified', dbt_valid_to, null)) last_salesqualified_date,
        min(iff(stage_name = 'Evaluation', dbt_valid_from, null)) first_evaluation_date,
        max(iff(stage_name = 'Evaluation', dbt_valid_to, null)) last_evaluation_date,
        min(iff(stage_name in ('Proposal / Negotiation','Proposal/Negotiation'), dbt_valid_from, null)) first_proposalnegotiation_date,
        max(iff(stage_name in ('Proposal / Negotiation','Proposal/Negotiation'), dbt_valid_to, null)) last_proposalnegotiation_date,
        min(iff(stage_name = 'Mutual Agreement', dbt_valid_from, null)) first_mutualagreement_date,
        max(iff(stage_name = 'Mutual Agreement', dbt_valid_to, null)) last_mutualagreement_date,
        min(iff(stage_name = 'Onboarding', dbt_valid_from, null)) first_onboarding_date,
        max(iff(stage_name = 'Onboarding', dbt_valid_to, null)) last_onboarding_date

    from {{ ref('sf_opportunities_snapshot') }}
    group by 1
)


    select
        opportunity_id,
    --days counting in each state
        datediff('days', first_prequalification_date, last_prequalification_date) days_in_prequalification,
        datediff('days', first_salesqualified_date, last_salesqualified_date) days_in_salesqualified,
        datediff('days', first_evaluation_date, last_evaluation_date) days_in_evaluation,
        datediff('days', first_proposalnegotiation_date, last_proposalnegotiation_date) days_in_proposalnegotiation,
        datediff('days', first_mutualagreement_date, last_mutualagreement_date) days_in_mutualagreement,
        datediff('days', first_onboarding_date, last_onboarding_date) days_in_onboarding,

        first_prequalification_date,
        first_salesqualified_date,
        first_evaluation_date,
        first_proposalnegotiation_date,
        first_mutualagreement_date,
        first_onboarding_date

    from stage_dates

    order by 1 asc
