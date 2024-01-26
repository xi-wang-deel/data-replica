include: "/looker/views/dbt_admin/base/fivetran_table_usage_monthly.view.lkml"

view: +fivetran_table_usage_monthly {

##################
#----Fivetran MEASURES----#
##################

#{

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

#}

}
