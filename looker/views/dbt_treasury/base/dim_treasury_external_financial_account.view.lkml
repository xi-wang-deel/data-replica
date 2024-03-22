view: dim_treasury_external_financial_account {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_treasury.dim_treasury_external_financial_account
    -- if prod -- analytics.dbt_treasury.dim_treasury_external_financial_account
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Created date:01/24/24;;
## Updated date:01/24/24;;
## Description:'TMS External Financial Account Details';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [external_financial_account_id, created_time, name, account_number, iban, swift]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: external_financial_account_id {
    type: number
    primary_key: yes
    group_label: " IDs"
    sql: ${TABLE}.external_financial_account_id ;;
    description: "Unique identifier for the Financial Account"
  }

  dimension: external_legal_entity_id {
    type: number
    group_label: " IDs"
    sql: ${TABLE}.external_legal_entity_id ;;
    description: "Unique identifier for the LE"
  }

  dimension: name {
    type: string
    sql: ${TABLE}.name ;;
    description: "Shows the external account name"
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
    description: "Timestamp for financial account last update"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: yes
    type: count
    drill_fields: [detail*]
  }

#}

}
