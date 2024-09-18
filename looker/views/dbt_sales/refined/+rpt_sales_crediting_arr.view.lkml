include: "/looker/views/dbt_sales/base/rpt_sales_crediting_arr.view.lkml"


view: +rpt_sales_crediting_arr {

 ################
 #     SUM      #
 ################


  measure: sum_credited_ARR {
    group_label: "Sum"
    type: sum
    sql: ${credited_arr}  ;;
    value_format_name: usd
    description: "Sum of Credited ARR"
  }

  measure: sum_expansion_arr {
    group_label: "Sum"
    type: sum
    sql: ${credited_arr}  ;;
    filters:  [credit_status: "Expansion"]
    value_format_name: usd
    description: "Sum of Credited ARR, where Credit Status = 'Expansion'"
  }

  measure: sum_new_business_arr {
    group_label: "Sum"
    type: sum
    sql: ${credited_arr}  ;;
    filters:  [credit_status: "New"]
    value_format_name: usd
    description: "Sum of Credited ARR, where Credit Status = 'New Business'"
  }

  measure: sum_other_arr {
    group_label: "Sum"
    type: sum
    sql: ${credited_arr}  ;;
    filters:  [credit_status: "-New, '-Expansion"]
    value_format_name: usd
    description: "Sum of Credited ARR, where Credit Status is not 'Expansion' nor 'New Business"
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
  }

  measure: avg_expansion_arr {
    group_label: "Average"
    type: average
    sql: ${credited_arr}  ;;
    filters:  [credit_status: "Expansion"]
    value_format_name: usd
    description: "Average of Credited ARR, where Credit Status = 'Expansion'"
  }

  measure: avg_new_business_arr {
    group_label: "Average"
    type: average
    sql: ${credited_arr}  ;;
    filters:  [credit_status: "New"]
    value_format_name: usd
    description: "Average of Credited ARR, where Credit Status = 'New Business'"
  }

  measure: avg_other_arr {
    group_label: "Average"
    type: average
    sql: ${credited_arr}  ;;
    filters:  [credit_status: "-New, '-Expansion"]
    value_format_name: usd
    description: "Average of Credited ARR, where Credit Status is not 'Expansion' nor 'New Business"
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
  }

  measure: median_expansion_arr {
    group_label: "Median"
    type: median
    sql: ${credited_arr}  ;;
    filters:  [credit_status: "Expansion"]
    value_format_name: usd
    description: "Median of Credited ARR, where Credit Status = 'Expansion'"
  }

  measure: median_new_business_arr {
    group_label: "Median"
    type: median
    sql: ${credited_arr}  ;;
    filters:  [credit_status: "New"]
    value_format_name: usd
    description: "Median of Credited ARR, where Credit Status = 'New Business'"
  }

  measure: median_other_arr {
    group_label: "Median"
    type: median
    sql: ${credited_arr}  ;;
    filters:  [credit_status: "-New, '-Expansion"]
    value_format_name: usd
    description: "Median of Credited ARR, where Credit Status is not 'Expansion' nor 'New Business"
  }

 ################
 #    FILTERS   #
 ################

  filter: credited_filter {
    type: yesno
    sql: ${TABLE}.is_credited = TRUE ;;
  }
}
