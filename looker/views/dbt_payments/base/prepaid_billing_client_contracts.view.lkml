view: prepaid_billing_client_contracts {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_payments.prepaid_billing_client_contracts
   -- if prod -- analytics.dbt_payments.prepaid_billing_client_contracts
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'Bohdan Karasov';;
## Created date: 04/19/24 ;;
## Updated date: 04/19/24 ;;
## Description: This table stores an agreement between Deel and the client where it is defined they will pay an amount which will be used to pay Deel Fees. As a reward, Deel agrees to give the client an extra amount of credit only to pay Deel Fees. The invoice for the amount of the contract is created at the start date of the contract.;;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [prepaid_billing_client_contract_id
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: prepaid_billing_client_contract_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.prepaid_billing_client_contract_id ;;
    description: "Primary Key for the table"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Reference to the organization that owns the contract"
  }

  dimension: invoice_id {
    type: number
    sql: ${TABLE}.invoice_id ;;
    description: "Reference to the invoice created to charge the client"
  }

  dimension: client_billing_entity_id {
    type: number
    sql: ${TABLE}.client_billing_entity_id ;;
    description: "Client legal entity id used for billing"
  }

  dimension: contract_pdf_url {
    type: string
    sql: ${TABLE}.contract_pdf_url ;;
    description: "URL to the place where pdf contract signed by client is saved"
  }

  dimension: currency {
    type: string
    sql: ${TABLE}.currency ;;
    description: "Currency on which the client have to paid the prepaid amount"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "At the creation of the contract it will be active, when the end date is reached it will be completed, if the contract is cancelled at any moment before completion it will be cancelled"
  }

  dimension: creation_method {
    type: string
    sql: ${TABLE}.creation_method ;;
    description: "Can get two values AUTOMATICALLY and MANUALLY"
  }

  dimension: billing_frequency {
    type: string
    sql: ${TABLE}.billing_frequency ;;
    description: "The frequency with which the prepaid billing statement is issued"
  }

  dimension: sync_reference {
    type: string
    sql: ${TABLE}.sync_reference ;;
    description: "The Salesforce synchronization reference key to match each contract with its opportunity"
  }

  dimension: prepaid_amount_total {
    type: number
    sql: ${TABLE}.prepaid_amount_total ;;
    description: "How much the client agreed to pay for the whole contract, it will be forecasted by sales depending on products usage"
  }

  dimension: amount_granted {
    type: number
    sql: ${TABLE}.amount_granted ;;
    description: "The total amount granted to the client, the client will receive this amount plus the prepaid as credit for fees"
  }

  dimension_group: start {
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
    sql: ${TABLE}.start_date ;;
    description: "The contract is going to have this date as start date. At this date the invoice must be created. It could be the same or after the creation date"
  }

  dimension_group: end {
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
    sql: ${TABLE}.end_date ;;
    description: "Contracts have a duration length, the end date is calculated from the start date"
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
    description: "Timestamp when the agreement record was created"
  }

  dimension_group: canceled {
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
    sql: ${TABLE}.canceled_at ;;
    description: "Timestamp when the agreement was canceled"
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
    description: "Timestamp when the agreement record was last updated"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}
