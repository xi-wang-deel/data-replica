view: fact_interest_rates {
  sql_table_name:
   -- if dev -- dev_analytics.treasury.fact_interest_rates
   -- if prod -- analytics.treasury.fact_interest_rates
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'VISHAL_GANDHI' ;;
## Created date:07/23/25;;
## Updated date:07/23/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: interest_rate_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.interest_rate_id ;;
    description: "interest rate id"
  }

  dimension: provider {
    type: string
    sql: ${TABLE}.provider ;;
    description: "external invoice provider"
  }

  dimension: currency {
    type: string
    sql: ${TABLE}.currency ;;
    description: "currency code"
  }

  dimension: credit_base_rate {
    type: number
    sql: ${TABLE}.credit_base_rate ;;
    description: "credit base rate for the currency for the given date"
  }

  dimension: debit_base_rate {
    type: number
    sql: ${TABLE}.debit_base_rate ;;
    description: "debit base rate for the currency for the given date"
  }

  dimension_group: date {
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
    sql: ${TABLE}.date ;;
    description: "Date for the interest rates"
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
    description: "created_at current timestamp of record"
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
    description: "updated_at current timestamp of updated record"
  }

#}

}
