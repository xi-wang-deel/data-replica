view: dim_treasury_account {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_treasury.dim_treasury_account
    -- if prod -- analytics.dbt_treasury.dim_treasury_account
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Created date:01/24/24;;
## Updated date:04/17/24;;
## Description:'TMS financial accounts';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [account_type, is_active, currency_name
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: financial_account_id {
    type: number
    group_label: " IDs"
    primary_key: yes
    sql: ${TABLE}.financial_account_id ;;
    description: "Unique identifier of each TMS financial account"
  }

  dimension: financial_institution_id {
    type: number
    group_label: " IDs"
    sql: ${TABLE}.financial_institution_id ;;
    description: "Unique identifier for the instition the financial account is linked to"
  }

  dimension: treasury_legal_entity_id {
    type: number
    group_label: " IDs"
    sql: ${TABLE}.treasury_legal_entity_id ;;
    description: "Unique identifier for the LE the financial account is linked to"
  }

  dimension: netsuite_account_id {
    type: number
    group_label: " IDs"
    sql: ${TABLE}.netsuite_account_id ;;
    description: "Unique identifier for the LE the financial account is linked to"
  }

  dimension: iban {
    type: string
    sql: ${TABLE}.iban ;;
    description: "Unique identifier for the International Bank Account Number of the account"
  }

  dimension: swift {
    type: string
    sql: ${TABLE}.swift ;;
    description: "Unique identifier for the swift transfer code"
  }

  dimension: account_number {
    type: string
    sql: ${TABLE}.account_number ;;
    description: "Unique number for the Bank Account"
  }

  dimension: routing_number {
    type: string
    sql: ${TABLE}.routing_number ;;
    description: "Unique identifier for the routing number"
  }

  dimension: currency_code {
    type: string
    sql: ${TABLE}.currency_code ;;
    description: "Unique identifier for the currecy of the account"
  }

  dimension: currency_name {
    type: string
    sql: ${TABLE}.currency_name ;;
    description: "Describes the currency name"
  }

  dimension: currency_type {
    type: string
    sql: ${TABLE}.currency_type ;;
    description: "Currency type, can be fiat or crypto"
  }

  dimension: account_use {
    type: string
    sql: ${TABLE}.account_use ;;
    description: "Describes the internal use we give to the account:
    1.Collection
    2.Contractor
    3.EOR
    4.EOR Funding
    5.PSP
    6.Savings"
  }

  dimension: account_type {
    type: string
    sql: ${TABLE}.account_type ;;
    description: "Describes the type of account:
            1.Cash assets
            2.Cash liability
            3.Money Market Account
            4.PSP Account
            5.Savings Account"
  }

  dimension: account_status {
    type: string
    sql: ${TABLE}.account_status ;;
    description: ""
  }

  dimension: name {
    type: string
    sql: ${TABLE}.name ;;
    description: "Account internal name"
  }

  dimension: account_deel_group {
    type: string
    sql: ${TABLE}.account_deel_group ;;
    description: "Describes if financial account name is: roots, legalpad, zeitgold, capbase or deel"
  }

  dimension: total_transactions {
    type: number
    sql: ${TABLE}.total_transactions ;;
    description: ""
  }

  dimension: total_transactions_before_opening_date {
    type: number
    sql: ${TABLE}.total_transactions_before_opening_date ;;
    description: ""
  }

  dimension: total_transactions_after_closing_date {
    type: number
    sql: ${TABLE}.total_transactions_after_closing_date ;;
    description: ""
  }

  dimension: is_active {
    type: yesno
    sql: ${TABLE}.is_active ;;
    description: "Flags if the account is currently active"
  }

  dimension_group: opening {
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
    sql: ${TABLE}.opening_date ;;
    description: "Timestamp with the account opening date"
  }

  dimension_group: closing {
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
    sql: ${TABLE}.closing_date ;;
    description: "Timestamp with the account closing date"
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
    description: "Timestamp for financial account creation"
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
