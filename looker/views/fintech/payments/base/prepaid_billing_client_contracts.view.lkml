view: prepaid_billing_client_contracts {
  sql_table_name:
   -- if dev -- dev_analytics.payments.prepaid_billing_client_contracts
   -- if prod -- analytics.payments.prepaid_billing_client_contracts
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
    fields: [prepaid_billing_client_contract_id,
      organization_id,
      status,
      start_date,
      end_date,
      prepaid_amount_total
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

  dimension: superseding_sync_reference {
    type: string
    sql: ${TABLE}.superseding_sync_reference ;;
    description: "The Salesforce synchronization reference key of the superseded deal to match each contract with its opportunity. Only applicable when `is_superseding` is `true`."
  }

  dimension: amount_granted {
    type: number
    sql: ${TABLE}.amount_granted ;;
    description: "The total amount granted to the client, the client will receive this amount plus the prepaid as credit for fees"
  }

  dimension: loyalty_credits {
    type: number
    sql: ${TABLE}.loyalty_credits ;;
    description: "Credits offered to clients who bundle multiple products, used to drive product adoption and revenue expansion"
  }

  dimension: partner_credits {
    type: number
    sql: ${TABLE}.partner_credits ;;
    description: "Credits offered to new clients that were referred by participating partners"
  }

  dimension: auto_renewal_opt_out_days {
    type: number
    sql: ${TABLE}.auto_renewal_opt_out_days ;;
    description: "Number of days of notice that the client must give to opt out of auto-renewing this contract"
  }

  dimension: credit_rollover_percent {
    type: number
    sql: ${TABLE}.credit_rollover_percent ;;
    description: "Specifies the percentage of the yearly order form cost than can be rolled over into the next year. Value is between 0 and 1."
    value_format_name: percent_0
  }

  dimension: is_superseding {
    type: yesno
    sql: ${TABLE}.is_superseding ;;
    description: "Boolean that marks if the contract is originated by a superseding deal"
  }

  dimension: has_auto_renewal {
    type: yesno
    sql: ${TABLE}.has_auto_renewal ;;
    description: "Boolean for whether the contract has the auto-renewal clause in the order form terms"
  }

  dimension: has_credit_rollover {
    type: yesno
    sql: ${TABLE}.has_credit_rollover ;;
    description: "Boolean for whether the contract has the credit rollover clause in the order form terms"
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

  dimension_group: auto_renewal_opt_out {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.auto_renewal_opt_out_date ;;
    description: "If the order form has auto renewal, this is the last date at which the client can give notice not to renew"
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
