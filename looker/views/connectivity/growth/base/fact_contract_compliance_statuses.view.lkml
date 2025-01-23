view: fact_contract_compliance_statuses {
  sql_table_name:
   -- if dev -- dev_analytics.product_growth.fact_contract_compliance_statuses
   -- if prod -- analytics.product_growth.fact_contract_compliance_statuses
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MARCO_MONG' ;;
## Created date:09/19/24;;
## Updated date:09/19/24;;
## Description:'This table provides the latest compliance status for IC contracts, along with contract details, organization info, and worker assessments.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: compliance_status_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.compliance_status_id ;;
    description: "The primary key of the table, uniquely identifying each row."
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}.contract_id ;;
    description: "Numerical contract ID from Deel platform"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
  }

  dimension: hris_profile_id {
    type: number
    sql: ${TABLE}.hris_profile_id ;;
    description: "Reference to profile on hris_profiles table"
  }

  dimension: misclassification_assessment_id {
    type: number
    sql: ${TABLE}.misclassification_assessment_id ;;
    description: "ID of the misclassification assessment"
  }

  dimension: compliance_status {
    type: string
    sql: ${TABLE}.compliance_status ;;
    description: "The overall compliance status of the contract based on worker assessment result, misclassification signal score or shield status."
  }

  dimension: contract_type_main {
    type: string
    sql: ${TABLE}.contract_type_main ;;
    description: "Main contract type, e.g. IC"
  }

  dimension: contract_type {
    type: string
    sql: ${TABLE}.contract_type ;;
    description: "Type of contract (payg tasks, time based, etc.)"
  }

  dimension: organization_name {
    type: string
    sql: ${TABLE}.organization_name ;;
    description: "The name of the organization when registering on Deel platform"
    }

  dimension: csm_name {
    type: string
    sql: ${TABLE}.csm_name ;;
    description: "Csm name"
    }

  dimension: worker_name {
    type: string
    sql: ${TABLE}.worker_name ;;
    description: "Full name of the worker."
    }

  dimension: worker_assessment_result {
    type: string
    sql: ${TABLE}.worker_assessment_result ;;
    description: "The result of the misclassification assessment, the type of worker suggested"
    }

  dimension: is_contract_active_now {
    type: yesno
    sql: ${TABLE}.is_contract_active_now ;;
    description: "Boolean flag to identify if contract is currently active"
    }

  dimension: has_worker_assessment {
    type: yesno
    sql: ${TABLE}.has_worker_assessment ;;
    description: "Flags if the contract has a worker with misclassification assessment."
    }

  dimension_group: compliance_status_created_at {
    type: time
    timeframes: [
    raw,
    time,
    date,
    week,
    month,
    quarter,
    year
    ]
    sql: ${TABLE}.compliance_status_created_at ;;
    description: "The timestamp when the row was created."
    }

  dimension_group: compliance_status_updated_at {
    type: time
    timeframes: [
    raw,
    time,
    date,
    week,
    month,
    quarter,
    year
    ]
    sql: ${TABLE}.compliance_status_updated_at ;;
    description: "The timestamp when the row was updated."
    }

  dimension_group: worker_assessment_updated_at {
    type: time
    timeframes: [
    raw,
    time,
    date,
    week,
    month,
    quarter,
    year
    ]
    sql: ${TABLE}.worker_assessment_updated_at ;;
    description: "Timestamp of when assessment was updated"
  }

#}

}
