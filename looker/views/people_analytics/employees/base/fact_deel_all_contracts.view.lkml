view: fact_deel_all_contracts {
  sql_table_name: 
   -- if dev -- dev_people_analytics.dbt_employees.fact_deel_all_contracts
   -- if prod -- people_analytics.dbt_employees.fact_deel_all_contracts
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'LUCAS_MANZATTO' ;;
## Created date:07/08/25;;
## Updated date:07/08/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "The PK of the table. The combination of the contract oid and its effective from date"
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}.contract_oid ;;
    description: "Unique Identifier of the Worker Contract (hashed string)"
  }

  dimension: work_statement_id {
    type: string
    sql: ${TABLE}.work_statement_id ;;
    description: "Worker Statement ID related to the contract"
  }

  dimension: deel_people_id {
    type: string
    sql: ${TABLE}.deel_people_id ;;
    description: "HRIS Profile ID of the Worker"
  }

  dimension: client_legal_entity_id {
    type: number
    sql: ${TABLE}.client_legal_entity_id ;;
    description: "Unique Identifier of the Deel Client Legal Entity. A single organization can have multiple legal entities."
  }

  dimension: worker_id {
    type: number
    sql: ${TABLE}.worker_id ;;
    description: "Worker ID of the Worker"
  }

  dimension: preferred_name {
    type: string
    sql: ${TABLE}.preferred_name ;;
    description: "The worker's full name."
  }

  dimension: work_email {
    type: string
    sql: ${TABLE}.work_email ;;
    description: "The worker's work email address."
  }

  dimension: detailed_status {
    type: string
    sql: ${TABLE}.detailed_status ;;
    description: "The detailed status of a worker. Some examples are: offboarding, pending_invite, onboarding_at_risk"
  }

  dimension: worker_status {
    type: string
    sql: ${TABLE}.worker_status ;;
    description: "Employment hiring status of the worker. Possible statuses include: 

draft - Quote is still a draft
quote_requires_changes - Quote requires changes regarding worker details, contract details, etc.
pending_invite - Pending an invitation to be sent to the worker
invited - Invitation to join Deel has been sent to the worker
onboarding - Worker is currently onboarding (e.g. pending signatures or document submissions)
onboarding_at_risk - Worker onboarding is at risk, i.e. close to deadlines
onboarding_overdue - Worker onboarding steps (e.g. signatures, documents) are overdue
onboarded - Worker is fully-onboarded
active - Worker is active i.e. working
offboarding - Worker is offboarding
inactive - Worker is no longer active"
  }

  dimension: contract_status {
    type: string
    sql: ${TABLE}.contract_status ;;
    description: "TBD"
  }

  dimension: employment_term_status {
    type: string
    sql: ${TABLE}.employment_term_status ;;
    description: "The status of the employment term. Can be one of the following: (active, outdated, declined, upcoming, initial, pending)"
  }

  dimension: is_primary {
    type: yesno
    sql: ${TABLE}.is_primary ;;
    description: "Indicates if the employment term is the primary one for the worker"
  }

  dimension: contract_type_main {
    type: string
    sql: ${TABLE}.contract_type_main ;;
    description: "Main contract type:
1. IC: Pay as you go or Fixed-term or Milestone (shielded contracts are also included)
2. EOR
3. GP
4. HRIS
5. PEO
6. CMOD"
  }

  dimension: job_title {
    type: string
    sql: ${TABLE}.job_title ;;
    description: "Job Title"
  }

  dimension: job_profile {
    type: string
    sql: ${TABLE}.job_profile ;;
    description: "A standardized classification that defines the responsibilities, required skills, and role expectations for a job, distinct from the job title."
  }

  dimension: job_level {
    type: string
    sql: ${TABLE}.job_level ;;
    description: ""
  }

  dimension: seniority_level {
    type: string
    sql: ${TABLE}.seniority_level ;;
    description: "Employment seniority level"
  }

  dimension: contract_country {
    type: string
    sql: ${TABLE}.contract_country ;;
    description: "Contract Country"
  }

  dimension: legal_entity_name {
    type: string
    sql: ${TABLE}.legal_entity_name ;;
    description: "Legal entity name"
  }

  dimension: is_active_employment_term {
    type: yesno
    sql: ${TABLE}.is_active_employment_term ;;
    description: "Flag indicating whether or not Employment term is currently active (only 1 active Employment Term per Contract)"
  }

  dimension: compensation_scale {
    type: string
    sql: ${TABLE}.compensation_scale ;;
    description: "Frequency (Hourly / Daily / Monthly / Etc.) in which worker gets paid."
  }

  dimension: compensation_currency {
    type: string
    sql: ${TABLE}.compensation_currency ;;
    description: "Compensation Currency."
  }

  dimension: compensation_rate {
    type: number
    sql: ${TABLE}.compensation_rate ;;
    description: "Raw compensation amount, not necessarily scaled to annual."
  }

  dimension: annualized_compensation_estimated {
    type: number
    sql: ${TABLE}.annualized_compensation_estimated ;;
    description: "Estimated Annual Compensation."
  }

  dimension: annualized_compensation_estimated_usd {
    type: number
    sql: ${TABLE}.annualized_compensation_estimated_usd ;;
    description: ""
  }

  dimension: on_target_commission {
    type: number
    sql: ${TABLE}.on_target_commission ;;
    description: "The amount paid for the commission"
  }

  dimension: target_commission_amount_estimated_usd {
    type: number
    sql: ${TABLE}.target_commission_amount_estimated_usd ;;
    description: "An estimated conversion of the workers commission in their local currency to USD. The conversion is done getting the latest available conversion rate"
  }

  dimension: target_bonus_amount {
    type: number
    sql: ${TABLE}.target_bonus_amount ;;
    description: "The paid amount for the bonus"
  }

  dimension: target_bonus_annual_amount_estimated_usd {
    type: number
    sql: ${TABLE}.target_bonus_annual_amount_estimated_usd ;;
    description: "An estimated conversion of the workers bonus in their local currency to USD. The conversion is done getting the latest available conversion rate"
  }

  dimension_group: worker_start {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.worker_start_date ;;
    description: "Contract Start Date corresponding to what is set in the Employment Terms"
  }

  dimension_group: expected_end_date {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.expected_end_date ;;
    description: "The expected end date of the contract based on the agreed terms of employment/termination.
Examples include a.) fixed-term contracts, or b.) contracts with an in-progress termination"
  }

  dimension_group: actual_end_date {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.actual_end_date ;;
    description: "Actual End Date of Contract.
This field is only filled if the contract's end date has already transpired.
It may be  different from the expected end date (e.g. Termination took a while to process, or expected end date is on a weekend/holiday, etc.)"
  }

  dimension_group: end_date {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.end_date ;;
    description: "The actual end date of the contract if actual end date is available. Otherwise, the expected end date of the contract.
In the Employment Terms table, this only corresponds to what is set in the Employment Terms - these details may have changed
in a future Employment Term for the contract."
  }

  dimension_group: effective_from {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.effective_from ;;
    description: "Date that Employment Term was effective from"
  }

  dimension_group: effective_to {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.effective_to ;;
    description: "Date that Employment Term is effective until"
  }

  dimension: is_last_amendment {
    type: yesno
    sql: ${TABLE}.is_last_amendment ;;
    description: "Flag to indicate if the amendment is the last one for a given contract"
  }

  dimension: has_contract_country_changed {
    type: yesno
    sql: ${TABLE}.has_contract_country_changed ;;
    description: "Indicates if the contract country has changed between the previous and current contract"
  }

  dimension: has_contract_type_main_changed {
    type: yesno
    sql: ${TABLE}.has_contract_type_main_changed ;;
    description: "Indicates if the contract type main has changed between the previous and current contract"
  }

  dimension: previous_contract_country {
    type: string
    sql: ${TABLE}.previous_contract_country ;;
    description: "The contract country of the previous contract"
  }

  dimension: previous_contract_type_main {
    type: string
    sql: ${TABLE}.previous_contract_type_main ;;
    description: "The contract type main of the previous contract"
  }

#}

}
