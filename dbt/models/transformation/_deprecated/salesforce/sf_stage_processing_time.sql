{{ config(
    materialized = 'table',
    schema = 'salesforce',
    tags = ['salesforce'],
    enabled = false
  )
}}

with stage_dates as (
    select
        opportunity_id,
        min(iff(stage_name = 'Pre-Qualification', partition_date, null)) as first_prequalification_date,
        max(iff(stage_name = 'Pre-Qualification', partition_date, null)) as last_prequalification_date,
        min(iff(stage_name = 'Sales Qualified', partition_date, null)) as first_salesqualified_date,
        max(iff(stage_name = 'Sales Qualified', partition_date, null)) as last_salesqualified_date,
        min(iff(stage_name = 'Evaluation', partition_date, null)) as first_evaluation_date,
        max(iff(stage_name = 'Evaluation', partition_date, null)) as last_evaluation_date,
        min(iff(stage_name in ('Proposal / Negotiation', 'Proposal/Negotiation'), partition_date, null)) as first_proposalnegotiation_date,
        max(iff(stage_name in ('Proposal / Negotiation', 'Proposal/Negotiation'), partition_date, null)) as last_proposalnegotiation_date,
        min(iff(stage_name = 'Mutual Agreement', partition_date, null)) as first_mutualagreement_date,
        max(iff(stage_name = 'Mutual Agreement', partition_date, null)) as last_mutualagreement_date,
        min(iff(stage_name = 'Onboarding', partition_date, null)) as first_onboarding_date,
        max(iff(stage_name = 'Onboarding', partition_date, null)) as last_onboarding_date

    from {{ ref('int_salesforce_opportunities_daily') }}
    group by 1
)


    select
        opportunity_id,
    --days counting in each state
        datediff('days', first_prequalification_date, last_prequalification_date) as days_in_prequalification,
        datediff('days', first_salesqualified_date, last_salesqualified_date) as days_in_salesqualified,
        datediff('days', first_evaluation_date, last_evaluation_date) as days_in_evaluation,
        datediff('days', first_proposalnegotiation_date, last_proposalnegotiation_date) as days_in_proposalnegotiation,
        datediff('days', first_mutualagreement_date, last_mutualagreement_date) as days_in_mutualagreement,
        datediff('days', first_onboarding_date, last_onboarding_date) as days_in_onboarding,

        first_prequalification_date,
        first_salesqualified_date,
        first_evaluation_date,
        first_proposalnegotiation_date,
        first_mutualagreement_date,
        first_onboarding_date

    from stage_dates

    order by 1 asc
