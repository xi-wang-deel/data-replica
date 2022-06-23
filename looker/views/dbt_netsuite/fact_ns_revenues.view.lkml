#view: fact_ns_revenues {
#   sql_table_name: dbt_netsuite.ns_revenues ;;

#   dimension: journal_entry_key {
#     primary_key: yes
#     hidden: yes
#     type: number
#     sql: ${TABLE}.journal_entry_key ;;
#   }

#   dimension: JE_event_type {
#     type: string
#     sql: ${TABLE}.je_event_type ;;
#     description: "Migrated Event Type from the Journal Entries"
#   }

#   dimension: entity_id {
#     type: number
#     sql: ${TABLE}.entity_id ;;
#     description: "Id for each Event from the Journal Entries Migration"
#   }

# dimension: journal_entry_id {
#   type: string
#   sql: ${TABLE}.journal_entry_id ;;
#   description: " Journal Entry Id in Netsuite"
# }

#   dimension: transaction_memo {
#     type: string
#     sql: ${TABLE}.transaction_memo ;;
#     description: "Transaction Description"
#   }

#   dimension: account_name {
#     type: string
#     sql: ${TABLE}.account_name ;;
#     description: "Account Description"
#   }

#   dimension: account_number {
#     type: number
#     sql: ${TABLE}.account_number ;;
#     description: "Account ID number"
#   }

#   dimension: deel_platform_customer_or_contractor_od {
#   type: number
#   sql: ${TABLE}.deel_platform_legal_entity_id ;;
#   description: "Id for the Customer or Contractor account associated with the Event"
# }

#   dimension_group: transaction {
#     type: time
#     datatype: timestamp
#     timeframes: [
#       raw,
#       time,
#       date,
#       week,
#       month,
#       quarter,
#       year,
#       hour_of_day,
#       day_of_week,
#       day_of_month,
#       month_name
#     ]
#     sql: ${TABLE}.transaction_date ;;
#   }

#   dimension: currency_name {
#     type: string
#     sql: ${TABLE}.currency_name ;;
#   }

#   dimension:revenue_usd {
#     type: number
#     sql: round(${TABLE}.transaction_amount,2) ;;
#   }

#   dimension: revenue_local_currency {
#     type: number
#     sql: round(${TABLE}.transaction_amount_foreign,2) ;;
#   }

#   dimension: exchange_rate {
#     type: number
#     sql: ${TABLE}.exchange_rate ;;
#   }

#   dimension: revenue_stream_id {
#     type: string
#     sql: ${TABLE}.revenue_stream_id ;;
#     description: "Id to Map the Revenue Streams"
#   }

#   dimension: updated_at {
#     type: date
#     hidden:  yes
#     sql: ${TABLE}.updated_at ;;
#   }



####### MEAUSRES  #######

# measure: revenue_in_usd {
#   type: sum
#   precision: 2
#   #value_format: "$0.00"
#   value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
#   sql: ${revenue_usd} ;;
#   drill_fields: [account_number, account_name,
#     organization.company_name, organization.company_size,
#     revenue_in_usd]
# }

# measure: revenue_in_local_currency {
#   type: sum
#   precision: 2
#   #value_format: "$0.00"
#   value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
#   sql: ${revenue_local_currency} ;;
#   drill_fields: [revenue_stream.revenue_category, revenue_stream.revenue_stream,
#     revenue_in_local_currency, organization.company_size,
#     revenue_in_local_currency]
# }


# measure: count {
#   type: count
# }



# }
#
