view: fact_g2n_report_item_variances {
  label: "fact_g2n_report_item_variances"
  sql_table_name:
   -- if dev -- dev_analytics.dbt_payroll.fact_g2n_report_item_variances
   -- if prod -- analytics.dbt_payroll.fact_g2n_report_item_variances
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Lam Dinh ;;
## Created date:03/27/2024;;
## Updated date:03/27/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    hidden: yes
    group_label: "IDs"
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "PK of the table"
  }

  dimension: g2n_report_item_variance_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.g2n_report_item_variance_id ;;
    description: "The ID of the variance"
  }

  dimension: payroll_report_column_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.payroll_report_column_id ;;
    description: "Payroll report column id"
  }

  dimension: payroll_event_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.payroll_event_id ;;
    description: "Payroll event id"
  }

  dimension: g2n_report_item_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.g2n_report_item_id ;;
    description: "G2n report item id of the variance"
  }

  dimension: last_g2n_report_item_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.last_g2n_report_item_id ;;
    description: "Last g2n report item id"
  }

  dimension: contract_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.contract_id ;;
    description: "Contract ID of the g2n report items variance"
  }

  dimension: variance_label {
    type: string
    group_label: "Variance information"
    sql: ${TABLE}.variance_label ;;
    description: "Variance's label"
  }

  dimension: variance_category {
    type: string
    group_label: "Variance information"
    sql: ${TABLE}.variance_category ;;
    description: "Variance's category"
  }

  dimension: variance_subcategory {
    type: string
    group_label: "Variance information"
    sql: ${TABLE}.variance_subcategory ;;
    description: "Subcategory of the variance"
  }

  dimension: variance_status {
    type: string
    group_label: "Variance information"
    sql: ${TABLE}.variance_status ;;
    description: "Status of the variance"
  }

  dimension: variance_value {
    type: number
    group_label: "Variance information"
    sql: ${TABLE}.variance_value ;;
    description: "Value of the variance"
  }

  dimension: last_variance_value {
    type: number
    group_label: "Variance information"
    sql: ${TABLE}.last_variance_value ;;
    description: "Last variance value"
  }

  dimension: variance_difference {
    type: number
    group_label: "Variance information"
    sql: ${TABLE}.variance_difference ;;
    description: "Variance difference in value between original and last value"
  }

  dimension: variance_percentual_difference {
    type: string
    group_label: "Variance information"
    sql: ${TABLE}.variance_percentual_difference ;;
    description: "Variance purcentual difference"
  }

  dimension_group: variance_created {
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
    sql: ${TABLE}.variance_created_at ;;
    description: "Variance created at timestamp"
  }

  dimension_group: variance_updated {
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
    sql: ${TABLE}.variance_updated_at ;;
    description: "Variance's updated at timestamp"
  }

  dimension_group: variance_explanation_created {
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
    sql: ${TABLE}.variance_explanation_created_at ;;
    description: "Variance's non automated explanation creation date"
  }

  dimension: g2n_report_item_variance_reason_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.g2n_report_item_variance_reason_id ;;
    description: "Id of the variance reason"
  }

  dimension: variance_reason_title {
    type: string
    group_label: "Variance information"
    sql: ${TABLE}.variance_reason_title ;;
    description: "Title of the variance's reason"
  }

  dimension: variance_reason_default_note {
    type: string
    group_label: "Variance information"
    sql: ${TABLE}.variance_reason_default_note ;;
    description: "Variance reason default note"
  }

  dimension: is_variance_reason_active {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.is_variance_reason_active ;;
    description: ""
  }

  dimension: has_custom_note {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.has_custom_note ;;
    description: "Boolean indicates whether the variance has custom note"
  }

  dimension_group: variance_reason_created {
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
    sql: ${TABLE}.variance_reason_created_at ;;
    description: "Variance's reason created at timestamp"
  }

  dimension: is_automated_explanation {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.is_automated_explanation ;;
    description: "Boolean indicates whether the variance has been explained automatically"
  }

  dimension: confidence {
    type: number
    group_label: "Variance information"
    sql: ${TABLE}.confidence ;;
    description: "Confidence level in automated variance explanation"
  }

  dimension_group: variance_automated_reason_created {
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
    sql: ${TABLE}.variance_automated_reason_created_at ;;
    description: "Variance's automated reason created at timestamp"
  }


  dimension: has_auto_prepopulated_reason {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.has_auto_prepopulated_reason ;;
    description: "Boolean indicates whether the auto explanation has been prepopulated for the variance"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_variances {
    hidden: no
    type: count_distinct
    sql: ${g2n_report_item_variance_id} ;;
    description: "Number of g2n report item variances"
    drill_fields: [detail*]
  }

  measure: count_variance_reasons {
    hidden: no
    type: count_distinct
    sql: ${g2n_report_item_variance_reason_id} ;;
    description: "Number of g2n report item variance reasons"
    drill_fields: [detail*]
  }

  measure: count_contracts {
    hidden: no
    type: count_distinct
    label: "Count Contracts with Variance"
    sql: ${contract_id} ;;
    description: "Number of contracts with variance"
    drill_fields: [detail*]
  }

  measure: count_contracts_with_auto_variance_explanation {
    hidden: no
    type: count_distinct
    label: "Count Contracts with Auto Variance Explanation"
    sql: case when ${is_automated_explanation} = true then ${contract_id} else null end ;;
    description: "Number of contracts with variance"
    drill_fields: [detail*]
  }

  measure: count_prepopulated_reason_variance {
    type: count_distinct
    label: "Count Prepopulated Variance"
    sql:  ${g2n_report_item_variance_id};;
    filters: [has_auto_prepopulated_reason: "yes"]
    description: "Number of prepopulated reason variance"
    drill_fields: [detail*]
  }

  measure: avg_confidence {
    hidden: no
    type: average
    label: "Avg Confidence"
    sql: ${confidence} ;;
    description: "Number of confidence for automated variance explanation"
    drill_fields: [detail*]
  }

  measure: count_explained_variance {
    type: count_distinct
    label: "Count Explained Variance"
    sql:  ${g2n_report_item_variance_id};;
    filters: [is_variance_reason_active: "yes"]
    description: "Number of explained variance"
    drill_fields: [detail*]
  }

  measure: count_auto_explained_variance {
    type: count_distinct
    label: "Count Auto Explained Variance"
    sql:  ${g2n_report_item_variance_id};;
    filters: [is_automated_explanation: "yes"]
    description: "Number of auto explained variance"
    drill_fields: [detail*]
  }

  measure: explained_variance_rate {
    type: number
    value_format_name: percent_2
    sql: ${count_explained_variance}/ NULLIF(${count_variances},0) ;;
  }

  measure: auto_explained_variance_rate {
    type: number
    value_format_name: percent_2
    sql: ${count_auto_explained_variance}/ NULLIF(${count_variances},0) ;;
  }

  measure: prepopulated_reason_variance_rate {
    type: number
    value_format_name: percent_2
    sql: ${count_prepopulated_reason_variance}/ NULLIF(${count_variances},0) ;;
  }


#}

}
