view: netsuite_account_changed_after_lock {
  sql_table_name: 
   -- if dev -- dev_analytics.treasury.netsuite_account_changed_after_lock
   -- if prod -- analytics.treasury.netsuite_account_changed_after_lock
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'CARLOS_LOPEZ' ;;
## Created date:08/27/25;;
## Updated date:08/27/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: financial_account_id {
    type: string
    sql: ${TABLE}.financial_account_id ;;
    description: "unique ID for locking db"
  }

  dimension: account_number {
    type: string
    sql: ${TABLE}.account_number ;;
    description: "The account number assigned to the account in NetSuite."
  }

  dimension: netsuite_account_id {
    type: string
    sql: ${TABLE}.netsuite_account_id ;;
    description: "Netsuite account id"
  }

  dimension: month {
    type: date
    sql: ${TABLE}.month ;;
    description: "monthly cycle"
  }

  dimension: posting_month {
    type: date
    sql: ${TABLE}.posting_month ;;
    description: "Month of the posting date of the netsuite transaction"
  }

  dimension: journal_entry_id {
    type: string
    sql: ${TABLE}.journal_entry_id ;;
    description: "NetSuite journal entry id"
  }

  dimension: transaction_id {
    type: string
    sql: ${TABLE}.transaction_id ;;
    description: "NetSuite transaction id"
  }

  dimension_group: tms_lock {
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
    sql: ${TABLE}.tms_lock_date ;;
    description: "Last date at which the account was locked"
  }

  dimension_group: transaction_created {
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
    sql: ${TABLE}.transaction_created_at ;;
    description: "Creation timestamp of the transaction in Netsuite"
  }

  dimension: netsuite_transaction_created_on {
    type: string
    sql: ${TABLE}.netsuite_transaction_created_on ;;
    description: "Flags if the transaction in netsuite has been created on the same day, or after the day of the lock."
  }

#}

}