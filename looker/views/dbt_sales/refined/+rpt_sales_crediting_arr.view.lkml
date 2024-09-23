include: "/looker/views/dbt_sales/base/rpt_sales_crediting_arr.view.lkml"


view: +rpt_sales_crediting_arr {

dimension: audit_source {
  group_label: "Crediting Details"
  type: string
  sql: case when ${audit_file_row} is not null and ${is_audit_override} then 'My Sales'
  when ${is_audit_override} then 'Gsheet'
  else 'Not Audited' end;;
  description: "Describes if the row was audited in My Sales or in a Google Sheet."
}


  measure: count_distinct {
    hidden: no
    type: count_distinct
    drill_fields: [detail*]
  }

 ################
 #     SUM      #
 ################


  measure: sum_credited_ARR {
    group_label: "Sum"
    type: sum
    sql: ${credited_arr}  ;;
    value_format_name: usd
    description: "Sum of Credited ARR"
    drill_fields: [detail*]
  }

  measure: sum_expansion_arr {
    group_label: "Sum"
    type: sum
    sql: ${credited_arr}  ;;
    filters:  [credit_status: "Expansion"]
    value_format_name: usd
    description: "Sum of Credited ARR, where Credit Status = 'Expansion'"
    drill_fields: [detail*]
  }

  measure: sum_new_business_arr {
    group_label: "Sum"
    type: sum
    sql: ${credited_arr}  ;;
    filters:  [credit_status: "New"]
    value_format_name: usd
    description: "Sum of Credited ARR, where Credit Status = 'New Business'"
    drill_fields: [detail*]
  }

  measure: sum_other_arr {
    group_label: "Sum"
    type: sum
    sql: ${credited_arr}  ;;
    filters:  [credit_status: "-New, '-Expansion"]
    value_format_name: usd
    description: "Sum of Credited ARR, where Credit Status is not 'Expansion' nor 'New Business"
    drill_fields: [detail*]
  }


 ################
 #   AVERAGES   #
 ################


  measure: avg_credited_ARR {
    group_label: "Average"
    type: average
    sql: ${credited_arr}  ;;
    value_format_name: usd
    description: "Average of Credited ARR"
    drill_fields: [detail*]
  }

  measure: avg_expansion_arr {
    group_label: "Average"
    type: average
    sql: ${credited_arr}  ;;
    filters:  [credit_status: "Expansion"]
    value_format_name: usd
    description: "Average of Credited ARR, where Credit Status = 'Expansion'"
    drill_fields: [detail*]
  }

  measure: avg_new_business_arr {
    group_label: "Average"
    type: average
    sql: ${credited_arr}  ;;
    filters:  [credit_status: "New"]
    value_format_name: usd
    description: "Average of Credited ARR, where Credit Status = 'New Business'"
    drill_fields: [detail*]
  }

  measure: avg_other_arr {
    group_label: "Average"
    type: average
    sql: ${credited_arr}  ;;
    filters:  [credit_status: "-New, '-Expansion"]
    value_format_name: usd
    description: "Average of Credited ARR, where Credit Status is not 'Expansion' nor 'New Business"
    drill_fields: [detail*]
  }


 ################
 #    MEDIAN    #
 ################


  measure: median_credited_ARR {
    group_label: "Median"
    type: median
    sql: ${credited_arr}  ;;
    value_format_name: usd
    description: "Median of Credited ARR"
    drill_fields: [detail*]
  }

  measure: median_expansion_arr {
    group_label: "Median"
    type: median
    sql: ${credited_arr}  ;;
    filters:  [credit_status: "Expansion"]
    value_format_name: usd
    description: "Median of Credited ARR, where Credit Status = 'Expansion'"
    drill_fields: [detail*]
  }

  measure: median_new_business_arr {
    group_label: "Median"
    type: median
    sql: ${credited_arr}  ;;
    filters:  [credit_status: "New"]
    value_format_name: usd
    description: "Median of Credited ARR, where Credit Status = 'New Business'"
    drill_fields: [detail*]
  }

  measure: median_other_arr {
    group_label: "Median"
    type: median
    sql: ${credited_arr}  ;;
    filters:  [credit_status: "-New, '-Expansion"]
    value_format_name: usd
    description: "Median of Credited ARR, where Credit Status is not 'Expansion' nor 'New Business"
    drill_fields: [detail*]
  }

 ################
 #    FILTERS   #
 ################

  filter: credited_filter {
    type: yesno
    sql: ${TABLE}.is_credited = TRUE ;;
  }
}
