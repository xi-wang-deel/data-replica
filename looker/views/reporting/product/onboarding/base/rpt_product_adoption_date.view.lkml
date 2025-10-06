view: rpt_product_adoption_date {
  sql_table_name:
   -- if dev -- dev_analytics.rpt_onboarding.rpt_product_adoption_date
   -- if prod -- analytics.rpt_onboarding.rpt_product_adoption_date
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:05/14/24;;
## Updated date:05/14/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "unique id for the record"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
  }

  dimension: product {
    type: string
    sql: ${TABLE}.product ;;
    description: "the product that was activated"
  }

  dimension: org_first_activated_product {
    type: string
    sql: ${TABLE}.org_first_activated_product ;;
    description: "the first product that was activated by the org"
  }

  dimension_group: created_date {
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
    sql: ${TABLE}.created_date ;;
    description: "Timestamp of the creation of the organization in Deel"
  }

  dimension_group: product_adoption_date {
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
    sql: ${TABLE}.product_adoption_date ;;
    description: "Timestamp of the activation of the product in Deel"
  }

  dimension_group: org_first_activation_date {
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
    sql: ${TABLE}.org_first_activation_date ;;
    description: "Timestamp of the activation of the first product in Deel"
  }

  dimension: days_to_activate {
    type: number
    sql: ${TABLE}.days_to_activate ;;
    description: "How many days it took the organization to activate the product"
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

  measure: average_days_to_activate {
    type: average
    value_format_name: decimal_1
    sql: ${days_to_activate} ;;
    drill_fields: [detail*]
    description: "How many days it took to activate the product on average"
  }

#}

}
