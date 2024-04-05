view: eor_incorrect_quote_validation_reports {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_eor.eor_incorrect_quote_validation_reports
    -- if prod -- analytics.dbt_eor.eor_incorrect_quote_validation_reports
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GISMERO' ;;
## Created date:28/02/24;;
## Updated date:28/02/24;;
## Description: Logs of feedback given by clients during the process of EOR contract creation, specifically filling job title and scope. Also shows the first contract created after each report. If time between the report and contract creation is less than 1 hour, assumes that it is the same contract being created.;;

#}


##################
#---DIMENSIONS---#
##################

#{

  dimension: quote_validation_report_id {
    type: number
    sql: ${TABLE}.quote_validation_report_id ;;
    primary_key: yes
    description: "Unique ID of the quote validation feedback report."
  }

  dimension: reporter_user_id {
    type: number
    sql: ${TABLE}.reporter_user_id ;;
    description: "Id of user who reports the incorrect validation"
  }

  dimension: eor_contract_id_first_created_after_report {
    type: number
    sql: ${TABLE}.eor_contract_id_first_created_after_report ;;
    description: "EOR Contract ID of the first contract created by client after submitting the incorrect quote validation report."
  }

  dimension: contract_id_first_created_after_report {
    type: number
    sql: ${TABLE}.contract_id_first_created_after_report ;;
    description: "Contract ID of the first contract created by client after submitting the incorrect quote validation report."
  }

  dimension: contract_oid_first_created_after_report {
    type: number
    sql: ${TABLE}.contract_oid_first_created_after_report ;;
    description: "Contract OID of the first contract created by client after submitting the incorrect quote validation report."
  }

  dimension: job_scope {
    type: string
    sql: ${TABLE}.job_scope ;;
    description: "Scope of the job"
  }

  dimension: job_title {
    type: string
    sql: ${TABLE}.job_title ;;
    description: "Title of the job"
  }

  dimension: additional_info {
    type: string
    sql: ${TABLE}.additional_info ;;
    description: "Additional info about why validation result is incorrect"
  }

  dimension: incorrect_job_title_result {
    type: yesno
    sql: ${TABLE}.incorrect_job_title_result ;;
    description: "Determines whether job title validation result is incorrect or not"
  }

  dimension: incorrect_job_scope_result {
    type: yesno
    sql: ${TABLE}.incorrect_job_scope_result ;;
    description: "Determines whether job scope validation result is incorrect or not"
  }

  dimension: was_contract_creation_completed {
    type: yesno
    sql: ${TABLE}.was_contract_creation_completed ;;
    description: "Boolean indicating if the contract being created upon submission of the incorrect quote validation report was finished being created. This assumes that if the first contract created after the report was created less than an hour after, then it must be the same contract that was being created."
  }

  dimension: time_from_report_to_first_contract_creation_minutes {
    type: number
    sql: ${TABLE}.time_from_report_to_first_contract_creation_minutes ;;
    description: "Minutes between submitting the incorrect quote validation report and creation of the first contract created by client after the report."
  }

  dimension_group: created_at {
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
    sql: ${TABLE}.created_at ;;
    description: "Report created timestamp"
  }

  dimension_group: updated_at {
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
    sql: ${TABLE}.updated_at ;;
    description: "Report updated timestamp"
  }

  dimension_group: contract_first_created_after_report_at {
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
    sql: ${TABLE}.contract_first_created_after_report_at ;;
    description: "Contract creation timestamp of the first contract created by client after submitting the incorrect quote validation report."
  }

#}

  }
