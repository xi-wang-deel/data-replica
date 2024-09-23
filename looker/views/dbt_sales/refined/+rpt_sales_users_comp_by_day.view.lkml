include: "/looker/views/dbt_sales/base/rpt_sales_users_comp_by_day.view.lkml"

view: +rpt_sales_users_comp_by_day {

###################
#       SUM       #
###################


  measure: sum_arr {
    group_label: "ARR/ACV"
    label: "Sum of All Credited ARR/ACV"
    type: sum
    sql: ${arr} ;;
    description: "Sum of Crediting ARR and Bookings Year 1 ACV."
    value_format_name: usd
    drill_fields: [detail*]
  }

  measure: sum_arr_expansion {
    group_label: "Credited ARR"
    label: "Sum of Expansion ARR"
    type: sum
    sql: ${arr_expansion} ;;
    description: "Sum of Credited ARR, where Credit Status = 'Expansion'"
    value_format_name: usd
    drill_fields: [detail*]
  }

  measure: sum_arr_new_business {
    group_label: "Credited ARR"
    label: "Sum of New Business ARR"
    type: sum
    sql: ${arr_new_business} ;;
    description: "Sum of Credited ARR, where Credit Status = 'New Business'"
    value_format_name: usd
    drill_fields: [detail*]
  }

  measure: sum_acv_cross_sell {
    group_label: "Bookings ACV"
    label: "Sum of Cross Sell ACV"
    type: sum
    sql: ${acv_cross_sell} ;;
    description: "Sum of Bookings Year 1 ACV, where Product Credit Type = 'Cross Sell'"
    value_format_name: usd
    drill_fields: [detail*]
  }

  measure: sum_acv_lock_in {
    group_label: "Bookings ACV"
    label: "Sum of Lock In ACV"
    type: sum
    sql: ${acv_lock_in} ;;
    description: "Sum of Bookings Year 1 ACV, where Product Credit Type = 'existing_product'"
    value_format_name: usd
    drill_fields: [detail*]
  }


###################
#    Averages     #
###################

  measure: avg_arr {
    group_label: "ARR/ACV"
    label: "Average of All Credited ARR/ACV"
    type: average
    sql: ${arr} ;;
    description: "Average of Crediting ARR and Bookings Year 1 ACV."
    value_format_name: usd
    drill_fields: [detail*]
  }

  measure: avg_arr_expansion {
    group_label: "Credited ARR"
    label: "Average of Expansion ARR"
    type: average
    sql: ${arr_expansion} ;;
    description: "Average of Credited ARR, where Credit Status = 'Expansion'"
    value_format_name: usd
    drill_fields: [detail*]
  }

  measure: avg_arr_new_business {
    group_label: "Credited ARR"
    label: "Average of New Business ARR"
    type: average
    sql: ${arr_new_business} ;;
    description: "Average of Credited ARR, where Credit Status = 'New Business'"
    value_format_name: usd
    drill_fields: [detail*]
  }

  measure: avg_acv_cross_sell {
    group_label: "Bookings ACV"
    label: "Average of Cross Sell ACV"
    type: average
    sql: ${acv_cross_sell} ;;
    description: "Average of Bookings Year 1 ACV, where Product Credit Type = 'Cross Sell'"
    value_format_name: usd
    drill_fields: [detail*]
  }

  measure: avg_acv_lock_in {
    group_label: "Bookings ACV"
    label: "Average of Lock In ACV"
    type: average
    sql: ${acv_lock_in} ;;
    description: "Average of Bookings Year 1 ACV, where Product Credit Type = 'existing_product'"
    value_format_name: usd
    drill_fields: [detail*]
  }


###################
#     Median      #
###################

  measure: median_arr {
    group_label: "ARR/ACV"
    label: "Median of All Credited ARR/ACV"
    type: median
    sql: ${arr} ;;
    description: "Median  of Crediting ARR and Bookings Year 1 ACV."
    value_format_name: usd
    drill_fields: [detail*]
  }

  measure: median_arr_expansion {
    group_label: "Credited ARR"
    label: "Median of Expansion ARR"
    type: median
    sql: ${arr_expansion} ;;
    description: "Median  of Credited ARR, where Credit Status = 'Expansion'"
    value_format_name: usd
    drill_fields: [detail*]
  }

  measure: median_arr_new_business {
    group_label: "Credited ARR"
    label: "Median of New Business ARR"
    type: median
    sql: ${arr_new_business} ;;
    description: "Median  of Credited ARR, where Credit Status = 'New Business'"
    value_format_name: usd
    drill_fields: [detail*]
  }

  measure: median_acv_cross_sell {
    group_label: "Bookings ACV"
    label: "Median of Cross Sell ACV"
    type: median
    sql: ${acv_cross_sell} ;;
    description: "Median  of Bookings Year 1 ACV, where Product Credit Type = 'Cross Sell'"
    value_format_name: usd
    drill_fields: [detail*]
  }

  measure: median_acv_lock_in {
    group_label: "Bookings ACV"
    label: "Median of Lock In ACV"
    type: median
    sql: ${acv_lock_in} ;;
    description: "Median  of Bookings Year 1 ACV, where Product Credit Type = 'existing_product'"
    value_format_name: usd
    drill_fields: [detail*]
  }



}
