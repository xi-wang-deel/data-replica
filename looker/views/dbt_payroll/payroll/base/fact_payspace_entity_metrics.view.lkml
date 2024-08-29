view: fact_payspace_entity_metrics {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_payroll.fact_payspace_entity_metrics
   -- if prod -- analytics.dbt_payroll.fact_payspace_entity_metrics
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ELIJAH_EVANS' ;;
## Created date:08/28/24;;
## Updated date:08/28/24;;
## Description:None;;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Primary key"
  }

  dimension: payspace_organization_id {
    type: string
    sql: ${TABLE}.payspace_organization_id ;;
    description: "Org ID for the Payspace Company Group ID field"
  }

  dimension: payspace_entity_id {
    type: number
    sql: ${TABLE}.payspace_entity_id ;;
    description: "Entity ID for the Payspace Company ID field"
  }

  dimension: payspace_entity_name {
    type: string
    sql: ${TABLE}.payspace_entity_name ;;
    description: "Name of the Payspace customer entity"
  }

  dimension: revenue_type {
    type: string
    sql: ${TABLE}.revenue_type ;;
    description: "Categorical field indicating what kind of revenue the row is classified as. 4 possible options: Recurring, Once Off, Periodic, -."
  }

  dimension: country {
    type: string
    sql: ${TABLE}.country ;;
    description: "Long-form country name of the Payspace customer entity being billed"
  }

  dimension: billing_currency {
    type: string
    sql: ${TABLE}.billing_currency ;;
    description: "Currency for the amount field"
  }

  dimension: agency {
    type: string
    sql: ${TABLE}.agency ;;
    description: "the name of the business partner or direct customer group associated with the company being billed."
  }

  dimension: is_managed_payspace {
    type: yesno
    sql: ${TABLE}.is_managed_payspace ;;
    description: "Boolean indicating whether it's a Managed Payspace customer"
  }

  dimension: is_active {
    type: yesno
    sql: ${TABLE}.is_active ;;
    description: "Boolean indicating whether it's an active customer"
  }

  dimension: employees_active {
    type: number
    sql: ${TABLE}.employees_active ;;
    description: "The number of employees billed from that entity in a given month"
  }

  dimension: payslips_billed {
    type: number
    sql: ${TABLE}.payslips_billed ;;
    description: "Count of payslips billed per cycle"
  }

  dimension: revenue_usd {
    type: number
    sql: ${TABLE}.revenue_usd ;;
    description: "Sum of Revenue converted to USD"
  }

  dimension_group: transaction_month {
    type: time
    timeframes: [
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.transaction_month ;;
    description: "Month of record"
  }

#}

}
