view: dim_treasury_transfers {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_treasury.dim_treasury_transfers
   -- if prod -- analytics.dbt_treasury.dim_treasury_transfers
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Created date:09/12/24;;
## Updated date:09/12/24;;
## Description:'Contains the information about the funding transfers between financial accounts';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: transfers_id {
    type: string
    group_label: " IDs"
    primary_key: yes
    sql: ${TABLE}.transfers_id ;;
    description: "pk"
  }

  dimension: authorizer_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.authorizer_id ;;
    description: "Authorised by"
  }

  dimension: currency_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.currency_id ;;
    description: "Currency used for the transfer"
  }

  dimension: creator_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.creator_id ;;
    description: "Added by"
  }

  dimension: funding_account_mapping_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.funding_account_mapping_id ;;
    description: "Id of the funding account mapping based on which transfer was created"
  }

  dimension: source_financial_account_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.source_financial_account_id ;;
    description: "Id of the sender financial account"
  }

  dimension: destination_financial_account_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.destination_financial_account_id ;;
    description: "Id of the receiver financial account"
  }

  dimension: incoming_financial_transaction_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.incoming_financial_transaction_id ;;
    description: "Id of the incoming financial transaction"
  }

  dimension: outgoing_financial_transaction_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.outgoing_financial_transaction_id ;;
    description: "Id of the outgoing financial transaction"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "Status of the money transfer (EXECUTED, NEW, REJECTED, FAILED, PROCESSING)"
  }

  dimension: client_ref {
    type: string
    sql: ${TABLE}.client_ref ;;
    description: "Unique, client reference of the transfer, sent to transfer provider and stored in payments.Payment.clientRef"
  }

  dimension: creator_type {
    type: string
    sql: ${TABLE}.creator_type ;;
    description: "Added by type (Admin, System)"
  }

  dimension: amount {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.amount ;;
    description: "Amount of money to be transferred"
  }

  dimension_group: authorised_at {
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
    sql: ${TABLE}.authorised_at ;;
    description: "When the transfer was authorised"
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
    description: "Created at"
  }

  dimension_group: updated_at {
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
    description: "Updated at"
  }

#}

}
