view: dim_treasury_financial_institution {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_treasury.dim_treasury_financial_institution
    -- if prod -- analytics.dbt_treasury.dim_treasury_financial_institution
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Created date:01/24/24;;
## Updated date:01/24/24;;
## Description:'TMS Financial Institution Details';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [country, provider, state
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: financial_institution_id {
    type: number
    group_label: " IDs"
    sql: ${TABLE}.financial_institution_id ;;
    description: "Unique identifier for the Financial Institution"
  }

  dimension: country {
    type: string
    sql: ${TABLE}.country ;;
    description: "Shows the Financial Institution Country"
  }

  dimension: address {
    type: string
    sql: ${TABLE}.address ;;
    description: "Shows the Financial Institution address"
  }

  dimension: city {
    type: string
    sql: ${TABLE}.city ;;
    description: "Shows the Financial Institution city"
  }

  dimension: type {
    type: string
    sql: ${TABLE}.type ;;
    description: "Describes the Financial Institution type:
            1.Bank
            2.Payment Service Provider"
  }

  dimension: legal_name {
    type: string
    sql: ${TABLE}.legal_name ;;
    description: "Shows the Financial Institution Legal Name"
  }

  dimension: provider {
    type: string
    sql: ${TABLE}.provider ;;
    description: "Describes the Financial Institution Provider:
            1.airwallex
            2.brex
            3.coinbase
            4.dlocal
            5.flutterwave
            6.gocardless
            7.idb
            8.jpmThirdParty
            9.jpmorgan
            10.manual
            11.mercury
            12.nium
            13.payoneer
            14.paypal
            15.ramp
            16.rapyd
            17.revolut
            18.stripe
            19.wise"
  }

  dimension: state {
    type: string
    sql: ${TABLE}.state ;;
    description: "Shows the Financial Institution state"
  }

  dimension: zip_code {
    type: string
    sql: ${TABLE}.zip_code ;;
    description: "Shows the Financial Institution zip code"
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
    hidden: yes
    type: count
    drill_fields: [detail*]
  }

#}

}
