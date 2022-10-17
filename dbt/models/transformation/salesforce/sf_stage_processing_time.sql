{{ config({
    "schema": "salesforce",
    "tags": ["salesforce"]
  })
}}

with stage_dates as (
    select
        opportunity_id,
        min(iff(STAGE_NAME = 'Pre-Qualification', DBT_VALID_FROM, null)) first_prequalification_date,
        max(iff(STAGE_NAME = 'Pre-Qualification', DBT_VALID_TO, null)) last_prequalification_date,
        min(iff(STAGE_NAME = 'Sales Qualified', DBT_VALID_FROM, null)) first_salesqualified_date,
        max(iff(STAGE_NAME = 'Sales Qualified', DBT_VALID_TO, null)) last_salesqualified_date,
        min(iff(STAGE_NAME = 'Evaluation', DBT_VALID_FROM, null)) first_evaluation_date,
        max(iff(STAGE_NAME = 'Evaluation', DBT_VALID_TO, null)) last_evaluation_date,
        min(iff(STAGE_NAME in ('Proposal / Negotiation','Proposal/Negotiation'), DBT_VALID_FROM, null)) first_proposalnegotiation_date,
        max(iff(STAGE_NAME in ('Proposal / Negotiation','Proposal/Negotiation'), DBT_VALID_TO, null)) last_proposalnegotiation_date,
        min(iff(STAGE_NAME = 'Mutual Agreement', DBT_VALID_FROM, null)) first_mutualagreement_date,
        max(iff(STAGE_NAME = 'Mutual Agreement', DBT_VALID_TO, null)) last_mutualagreement_date,
        min(iff(STAGE_NAME = 'Onboarding', DBT_VALID_FROM, null)) first_onboarding_date,
        max(iff(STAGE_NAME = 'Onboarding', DBT_VALID_TO, null)) last_onboarding_date

    from TRANSFORMATION.DBT_SALESFORCE.SF_OPPORTUNITIES_SNAPSHOT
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

    order by OPPORTUNITY_ID asc
