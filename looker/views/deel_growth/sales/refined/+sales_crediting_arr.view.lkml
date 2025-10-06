include: "../base/sales_crediting_arr.view.lkml"


view: +sales_crediting_arr {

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
    filters:  [credit_status: "expansion"]
    value_format_name: usd
    description: "Sum of Credited ARR, where Credit Status = 'expansion'"
    drill_fields: [detail*]
  }

  measure: sum_new_business_arr {
    group_label: "Sum"
    type: sum
    sql: ${credited_arr}  ;;
    filters:  [credit_status: "new"]
    value_format_name: usd
    description: "Sum of Credited ARR, where Credit Status = 'New Business'"
    drill_fields: [detail*]
  }

  measure: sum_other_arr {
    group_label: "Sum"
    type: sum
    sql: ${credited_arr}  ;;
    filters:  [credit_status: "-new, '-expansion"]
    value_format_name: usd
    description: "Sum of Credited ARR, where Credit Status is not 'expansion' nor 'New Business"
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
    filters:  [credit_status: "expansion"]
    value_format_name: usd
    description: "Average of Credited ARR, where Credit Status = 'expansion'"
    drill_fields: [detail*]
  }

  measure: avg_new_business_arr {
    group_label: "Average"
    type: average
    sql: ${credited_arr}  ;;
    filters:  [credit_status: "new"]
    value_format_name: usd
    description: "Average of Credited ARR, where Credit Status = 'New Business'"
    drill_fields: [detail*]
  }

  measure: avg_other_arr {
    group_label: "Average"
    type: average
    sql: ${credited_arr}  ;;
    filters:  [credit_status: "-new, '-expansion"]
    value_format_name: usd
    description: "Average of Credited ARR, where Credit Status is not 'expansion' nor 'New Business"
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
    filters:  [credit_status: "expansion"]
    value_format_name: usd
    description: "Median of Credited ARR, where Credit Status = 'expansion'"
    drill_fields: [detail*]
  }

  measure: median_new_business_arr {
    group_label: "Median"
    type: median
    sql: ${credited_arr}  ;;
    filters:  [credit_status: "new"]
    value_format_name: usd
    description: "Median of Credited ARR, where Credit Status = 'New Business'"
    drill_fields: [detail*]
  }

  measure: median_other_arr {
    group_label: "Median"
    type: median
    sql: ${credited_arr}  ;;
    filters:  [credit_status: "-new, '-expansion"]
    value_format_name: usd
    description: "Median of Credited ARR, where Credit Status is not 'expansion' nor 'New Business"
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
