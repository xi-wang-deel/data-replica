view: rpt_recurring_items_potential_adopters {
  label: "rpt_recurring_items_potential_adopters"
  sql_table_name:
    -- if dev -- dev_analytics.dbt_payroll.rpt_recurring_items_potential_adopters
    -- if prod -- analytics.dbt_payroll.rpt_recurring_items_potential_adopters
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Kamau Waiharo ;;
## Created date:02/02/2024;;
## Updated date:02/02/24;;
## Description:'This view has a list of entities potential candidates for recurring items features';;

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

  dimension: payroll_legal_entity_id {
    type: string
    sql: ${TABLE}.payroll_legal_entity_id ;;
    description: "Legal Entity ID"
  }

  dimension: legal_entity_name {
    type: string
    sql: ${TABLE}.legal_entity_name ;;
    description: "Legal Entity Name"
  }

  dimension: payroll_event_id {
    type: string
    sql: ${TABLE}.payroll_event_id ;;
    description: "Payroll Cycle identifier"
  }


  dimension: cycle_start_date {
    type: string
    sql: ${TABLE}.cycle_start_date ;;
    description: "Payroll Cycle Start Date"
  }


  dimension: cycle_end_date {
    type: string
    sql: ${TABLE}.cycle_end_date ;;
    description: "Payroll Cycle end Date"
  }


  dimension: payroll_item_type {
    type: string
    sql: ${TABLE}.payroll_item_type ;;
    description: "Payroll Item Type"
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
    sql: ${TABLE}.payroll_item_name ;;
    description: "Name of the recurring payroll item"
  }



#}

##################
#----MEASURES----#
##################

#{

  measure: count_employments{
    type: sum
    sql: ${TABLE}.count_employments;;
    description: "The number of contracts in a payroll cycle"
  }

#}

}
