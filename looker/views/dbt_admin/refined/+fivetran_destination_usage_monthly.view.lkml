include: "/looker/views/dbt_admin/base/fivetran_destination_usage_monthly.view.lkml"

view: +fivetran_destination_usage_monthly {

##################
#----Fivetran MEASURES----#
##################

#{


  measure: sum_credits_spent {
    type: sum
    sql: ${TABLE}.credits_spent ;;
    description: ""
  }

  measure: sum_dollars_spent {
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.dollars_spent ;;
    description: ""
  }

  measure: sum_active_rows_free_monthly {
    type: sum
    sql: ${TABLE}.active_rows_free_monthly ;;
    description: ""
  }

  measure: sum_active_rows_paid_monthly {
    type: sum
    sql: ${TABLE}.active_rows_paid_monthly ;;
    description: ""
  }

  measure: sum_active_rows_total_monthly {
    type: sum
    sql: ${TABLE}.active_rows_total_monthly ;;
    description: ""
  }

  measure: sum_credits_spent_per_million_mar {
    type: sum
    sql: ${TABLE}.credits_spent_per_million_mar ;;
    description: ""
  }

  measure: sum_mar_per_credit_spent {
    type: sum
    sql: ${TABLE}.mar_per_credit_spent ;;
    description: ""
  }

  measure: sum_amount_spent_per_million_mar {
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.amount_spent_per_million_mar ;;
    description: ""
  }

  measure: sum_mar_per_amount_spent {
    type: sum
    sql: ${TABLE}.mar_per_amount_spent ;;
    description: ""
  }

#}

}
