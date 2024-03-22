view: rpt_payroll_recurring_items_category {
  label: "rpt_payroll_recurring_items_category"
  sql_table_name:
    -- if dev -- dev_analytics.dbt_payroll.rpt_payroll_recurring_items_category
    -- if prod -- analytics.dbt_payroll.rpt_payroll_recurring_items_category
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Kamau Waiharo ;;
## Created date:01/09/2023;;
## Updated date:01/09/23;;
## Description:'this view stores payroll recurring items categories';;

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
    primary_key: yes
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique key"
  }

  dimension: payroll_event_id {
    type: string
    sql: ${TABLE}.payroll_event_id ;;
    description: "Payroll Cycle identifier"
  }

  dimension: payroll_item_category {
    type: string
    sql: ${TABLE}.payroll_item_category ;;
    description: "Category of the recurring payroll item"
  }

  dimension: payroll_item_sub_category {
    type: string
    sql: ${TABLE}.payroll_item_sub_category ;;
    description: "Sub category of the recurring payroll item"
  }

  dimension: payroll_item_name {
    type: string
    sql: ${TABLE}.payroll_item_label ;;
    description: "Name of the recurring payroll item"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: active_employee_recurring_items{
    type: sum
    sql: ${TABLE}.active_employee_recurring_items;;
    description: "The total recurring items active in a payroll cycle"
  }

  measure: amount_recurring_items{
    type: sum
    value_format_name: usd
    sql: ${TABLE}.amount_recurring_items ;;
    description: "The total amount associated with recurring items active in a payroll cycle"
  }

#}

}
