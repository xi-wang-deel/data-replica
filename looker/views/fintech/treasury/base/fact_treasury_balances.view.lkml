view: fact_treasury_balances {
  sql_table_name:
    -- if dev -- dev_analytics.treasury.fact_treasury_balances
    -- if prod -- analytics.treasury.fact_treasury_balances
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Created date:01/24/24;;
## Updated date:01/24/24;;
## Description:'Table with balances created in TMS';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [creator_type, creator_email, balance
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: balance_id {
    type: number
    group_label: " IDs"
    primary_key: yes
    sql: ${TABLE}.balance_id ;;
    description: "Unique identifier of each TMS balance"
  }

  dimension: financial_account_key {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.financial_account_key ;;
    description: "Key identifier of each TMS financial account"
  }

  dimension: financial_account_id {
    type: number
    group_label: " IDs"
    sql: ${TABLE}.financial_account_id ;;
    description: "Unique identifier of each TMS financial account"
  }

  dimension: creator_email {
    type: string
    sql: ${TABLE}.creator_email ;;
    description: "Shows the Transaction Creator Email"
  }

  dimension: creator_type {
    type: string
    sql: ${TABLE}.creator_type ;;
    description: "Describes if the transaction was created by the system or manual"
  }

  dimension: provider {
    type: string
    sql: ${TABLE}.provider ;;
    description: "Shows the Account Provider"
  }

  dimension: name {
    type: string
    sql: ${TABLE}.name ;;
    description: "Shows the Account Name"
  }

  dimension: currency {
    type: string
    sql: ${TABLE}.currency ;;
    description: "Shows the Account Currency"
  }

  dimension: balance {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.balance ;;
    description: "Shows the Account Balance in LC"
  }

  dimension: usd_balance {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.usd_balance ;;
    description: "Shows the historical balance in USD for that account"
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
      year,
      day_of_month
    ]
    sql: ${TABLE}.created_at ;;
    description: "Timestamp for financial account creation"
  }

  dimension: _fivetran_deleted {
    type: yesno
    hidden: yes
    sql: ${TABLE}._fivetran_deleted ;;
    description: ""
  }

  dimension_group: _fivetran_synced {
    type: time
    hidden: yes
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}._fivetran_synced ;;
    description: ""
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
