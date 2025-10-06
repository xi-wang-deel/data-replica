view: dim_mobility_revenue_breakdown {
  sql_table_name:
   -- if dev -- dev_analytics.mobility.dim_mobility_revenue_breakdown
   -- if prod -- analytics.mobility.dim_mobility_revenue_breakdown
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'FLORIS_EEKEN' ;;
## Created date:09/11/25;;
## Updated date:09/11/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    primary_key: yes
    sql: ${TABLE}.unique_key ;;
    description: "Surrogate key used as unique key made by transaction_id, invoice_id"
  }

  dimension: invoice_id {
    type: number
    sql: ${TABLE}.invoice_id ;;
    description: "Identifier of the payment statement/parent invoice that is the source of this revenue."
  }

  dimension: revenue_stream_id {
    type: number
    sql: ${TABLE}.revenue_stream_id ;;
    description: "Identifier of a revenue stream."
  }

  dimension: case_id {
    type: string
    sql: ${TABLE}.case_id ;;
    description: "Unique ID for the record"
  }

  dimension: country {
    type: string
    sql: ${TABLE}.country ;;
    description: "Country of the case/contract"
  }

  dimension: deel_region {
    type: string
    sql: ${TABLE}.deel_region ;;
    description: "Deel region for the case country"
  }

  dimension: visa_type {
    type: string
    sql: ${TABLE}.visa_type ;;
    description: "Type of the visa mobility."
  }

  dimension: case_type_name {
    type: string
    sql: ${TABLE}.case_type_name ;;
    description: "Name of the case type"
  }

  dimension: case_status {
    type: string
    sql: ${TABLE}.case_status ;;
    description: "Status of the case ID."
  }

  dimension: is_application_case {
    type: yesno
    sql: ${TABLE}.is_application_case ;;
    description: "boolean for the case being part of a visa application process"
  }

  dimension: is_case_completed {
    type: yesno
    sql: ${TABLE}.is_case_completed ;;
    description: "Boolean for the case being completed"
  }

  dimension: applicant_type {
    type: string
    sql: ${TABLE}.applicant_type ;;
    description: "profile type of the applicant"
  }

  dimension: has_previous_case {
    type: yesno
    sql: ${TABLE}.has_previous_case ;;
    description: "boolean for the case having a case created previously"
  }

  dimension: contract_type {
    type: string
    sql: ${TABLE}.contract_type ;;
    description: "Type of contract (pay-as-you-go tasks, time-based, etc.). This type includes all types of contracts (agreements, MSAs, etc.) that exist in the contract table."
  }

  dimension: contract_type_main {
    type: string
    sql: ${TABLE}.contract_type_main ;;
    description: "Main contract type:
      1. IC: Pay-as-you-go or Fixed-term or Milestone (shielded contracts are also included)
      2. EOR
      3. GP
      4. HRIS
      5. PEO
      6. CMOD"
  }

  dimension: is_revenue_without_contract {
    type: yesno
    sql: ${TABLE}.is_revenue_without_contract ;;
    description: "Indicates whether the revenue is associated with a contract. Derived as `true` if `contract_id` is null, otherwise `false`."
  }

  dimension: standalone_eor_revenue {
    type: string
    sql: ${TABLE}.standalone_eor_revenue ;;
    description: "Indicates whether the revenue is standalone or associated with an EOR (Employer of Record). Derived as:
    - `eor` if `case_type_name` contains eor or `contract_type_main` is eor.
    - `standalone` otherwise."
  }

  dimension: mobility_solutions_consultant {
    type: string
    sql: ${TABLE}.mobility_solutions_consultant ;;
    description: "Immigration owner of the account attached to the revenue"
  }

  dimension: mobility_solutions_consultant_id {
    type: string
    sql: ${TABLE}.mobility_solutions_consultant_id ;;
    description: "Immigration owner Id of the account attached to the revenue"
  }

  dimension: is_top_10_country {
    type: yesno
    sql: ${TABLE}.is_top_10_country ;;
    description: "Is the country in the top 10 in terms of revenue volume in the past 6 months"
  }

  dimension: is_top_10_visa_type {
    type: yesno
    sql: ${TABLE}.is_top_10_visa_type ;;
    description: "Is the visa type in the top 10 in terms of revenue volume in the past 6 months"
  }

#}

}
