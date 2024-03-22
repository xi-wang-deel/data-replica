view: deel_billing_credits {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_payments.deel_billing_credits
    -- if prod -- analytics.dbt_payments.deel_billing_credits
    ;;

##################
#---DESCRIPTION---#
##################
## Owner: DENNIS LUO
## Created date:12/12/23
## Updated date:12/12/23
## Data Owner: Dennis Luo (Revenue & Growth) & Matt Chequers (Payments)
## Slack Channel ID: D059V4XUXFW
## View used to provide Deel Billing Credit Stats for CSM Metrics

##################
#---DIMENSIONS---#
##################

  dimension: balance_transaction_id {
    type: string
    sql: ${TABLE}.balance_transaction_id ;;
    description: "Unique id of issued Deel Billing Credits which links back to balance transactions table"
  }

  dimension: actor_id {
    type: number
    sql: ${TABLE}.actor_id ;;
    description: "User id who issued selected Deel Billing Credits to client"
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
  }

  dimension: organization_name {
    type: string
    sql: ${TABLE}.organization_name ;;
    description: "Name of each organization in the Deel platform"
  }

  dimension: csm {
    type: string
    sql: ${TABLE}.csm ;;
    description: "User name of the CSM agent/team"
  }

  dimension: credit_owner {
    type: string
    sql: ${TABLE}.credit_owner ;;
    description: "Person responsible for selected Deel Billing Credits issued to client"
  }

  dimension: actor_email {
    type: string
    sql: ${TABLE}.actor_email ;;
    description: "User email who issued selected Deel Billing Credits to client"
  }

  dimension: granted_reason {
    type: string
    sql: ${TABLE}.granted_reason ;;
    description: "Reason for issuing selected Deel Billing Credits to client"
  }

  dimension: credit_amount {
    type: string
    sql: ${TABLE}.credit_amount ;;
    description: "The amount of Deel Billing Credits issued to client"
    value_format_name: currency_value_format
  }

  dimension_group: created_at {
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
    description: "Timestamp of when Deel Billing Credits were issued to client"
  }
}
