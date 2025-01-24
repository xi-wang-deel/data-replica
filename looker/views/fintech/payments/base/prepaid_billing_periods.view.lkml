
view: prepaid_billing_periods {
  sql_table_name:
   -- if dev -- dev_analytics.payments.prepaid_billing_periods
   -- if prod -- analytics.payments.prepaid_billing_periods
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MIGUEL_CHAMBEL' ;;
## Created date:10/23/24;;
## Updated date:10/23/24;;
## Description:'This table stores the installments of all prepaid billing agreements between Deel and the client where it is defined they will pay an amount which will be used to pay Deel Fees.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: prepaid_billing_period_id {
    primary_key: yes
    type: number
    sql: ${TABLE}.prepaid_billing_period_id ;;
    description: "Primary Key for the table"
  }

  dimension: prepaid_billing_client_contract_id {
    type: number
    sql: ${TABLE}.prepaid_billing_client_contract_id ;;
    description: "Reference to the prepaid billing contract ID in `prepaid_billing_client_contracts` table."
  }

  dimension: invoice_id {
    type: number
    sql: ${TABLE}.invoice_id ;;
    description: "Reference to the installment invoice created to charge the client"
  }

  dimension_group: invoice_start {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.start_date ;;
    description: "The start date of the period which this installment relates to. Depends on the contract's billing frequency."
  }

  dimension_group: invoice_end {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.end_date ;;
    description: "The end date of the period which this installment relates to. Depends on the contract's billing frequency."
  }

  dimension_group: invoice_issue {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.invoice_issue_date ;;
    description: "Date when installment's invoice was issued"
  }

  dimension_group: created {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_at ;;
    description: "Timestamp when the installment record was created"
  }

  dimension_group: updated {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.updated_at ;;
    description: "Timestamp when the installment record was last updated"
  }

  dimension_group: funded {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.funded_at ;;
    description: "Timestamp when the installment funds arrived"
  }

#}

}
