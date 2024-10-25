include: "/looker/views/dbt_credit_control/base/fact_credit_control.view.lkml"

view: +fact_credit_control {

##################
#---VIEW ADMIN---#
##################

## Owner: Bohdan Karasov
## Created date: 06/21/24
## Updated date: 06/21/24
## Description: Table for data about storing overdue invoices.


##################
#---PARAMETERS---#
##################

#{

#}

############
#---SETS---#
############

#{


#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

dimension: days_after_issued_date_cnt {
  type: number
  group_label: "1) Invoice Details"
  sql: datediff(day, ${issued_date}, ${day_date});;
  description: "The number of days after issued date (in some cases issued date might be after due date)."
}

#}

#################
#--- MEASURES ---#
#################

#{

  measure: total_amount_ovedue_usd {
    group_label: "1) Total Amounts"
    type: sum
    sql: ${amount_usd} ;;
    value_format_name: usd
    description: "The sum of amount USD"
    drill_fields: [detail*]
  }

  measure: count_overdue_invoices {
    group_label: "2) Total Counts"
    type: count_distinct
    sql: ${invoice_id} ;;
    description: "The number of overdue invoices"
    drill_fields: [detail*]
  }

  measure: count_organizations {
    group_label: "2) Total Counts"
    type: count_distinct
    sql: ${organization_id} ;;
    description: "The number of organizations with overdue invoices"
    drill_fields: [detail*]
  }

  measure: total_amount_ovedue_more_30d_usd {
    group_label: "1) Total Amounts"
    type: sum
    filters: [overdue_days_cnt: ">30"]
    sql: ${amount_usd} ;;
    value_format_name: usd
    description: "The sum of amount USD for more than 30 days"
    drill_fields: [detail*]
  }

  measure: count_overdue_invoices_more_30d {
    group_label: "2) Total Counts"
    type: count_distinct
    filters: [overdue_days_cnt: ">30"]
    sql: ${invoice_id} ;;
    description: "The number of overdue invoices for more than 30 days"
    drill_fields: [detail*]
  }

  measure: max_overdue_days_cnt {
    group_label: "3) Max Measures"
    type: max
    sql: ${overdue_days_cnt} ;;
    description: "The maximum number of days invoice is overdue"
    drill_fields: [detail*]
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{


#}

}
