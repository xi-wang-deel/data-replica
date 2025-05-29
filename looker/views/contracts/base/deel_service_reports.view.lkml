view: deel_service_reports {
  sql_table_name:
    -- if dev -- dev_analytics.contracts.deel_service_reports
    -- if prod -- analytics.contracts.deel_service_reports
    ;;

  dimension: amount {
    type: number
    description: "Amount to pay"
    sql: ${TABLE}."AMOUNT" ;;
  }

  dimension: contract_id {
    description: "ID of the contract"
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: count {
    description: "Service item count"
    type: number
    sql: ${TABLE}."COUNT" ;;
  }

  dimension_group: created {
    description: "Creation date of the service report record"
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
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: deleted {
    description: "Deletion date of the service report record"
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
    sql: CAST(${TABLE}."DELETED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: description {
    description: "Description of the service"
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
  }

  dimension: dpa_agreement_id {
    description: "ID of the DPA agreement"
    type: number
    sql: ${TABLE}."DPA_AGREEMENT_ID" ;;
  }

  dimension: equipment_id {
    description: "ID of the equipment"
    type: number
    sql: ${TABLE}."EQUIPMENT_ID" ;;
  }

  dimension: guarantee_id {
    description: "ID of the guarantee"
    type: number
    sql: ${TABLE}."GUARANTEE_ID" ;;
  }

  dimension: hofy_equipment_id {
    description: "ID of the Hofy equipment"
    type: number
    sql: ${TABLE}."HOFY_EQUIPMENT_ID" ;;
  }

  dimension: invoice_id {
    description: "ID of the invoice"
    type: number
    sql: ${TABLE}."INVOICE_ID" ;;
  }

  dimension: organization_id {
    description: "ID of the organization"
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: period_id {
    description: "Period of the report"
    type: string
    sql: ${TABLE}."PERIOD_ID" ;;
  }

  dimension: profile_id {
    description: "ID of the profile"
    type: number
    sql: ${TABLE}."PROFILE_ID" ;;
  }

  dimension: servicereports_id {
    description: "Primary key"
    primary_key: yes
    type: number
    sql: ${TABLE}."SERVICEREPORTS_ID" ;;
  }

  dimension: status {
    description: "Status of the invoice"
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: team_id {
    description: "ID of the team"
    type: number
    sql: ${TABLE}."TEAM_ID" ;;
  }

  dimension: type {
    description: "Type of report"
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

  dimension: wework_access_id {
    description: "ID of the WeWork access pass"
    type: number
    sql: ${TABLE}."WEWORK_ACCESS_ID" ;;
  }


##### MEASURES #####


  measure: count_service_report_id {
    description: "Distinct count of the service report records"
    type: count
    drill_fields: [servicereports_id, created_raw, contract_id, description, deleted_raw]
  }

  measure: sum_amount {
    label: "Sum Amount LC"
    description: "The sum of the amount in local currency"
    type: sum
    sql: ${amount} ;;
    drill_fields: [servicereports_id, created_raw, contract_id, description, deleted_raw]
  }

  # we need to add this in dbt
  # measure: sum_amount_usd {
  #   description: "The sum of the amount in USD"
  #   type: sum
  #   value_format_name: usd
  #   sql: div0(${amount}, ${child_invoices.fx_rate}) ;;
  #   drill_fields: [servicereports_id, created_raw, contract_id, description, deleted_raw]
  # }

  measure: count_distinct_organizations {
    description: "Count distinct organizations"
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [servicereports_id, created_raw, contract_id, description, deleted_raw]
  }

}
