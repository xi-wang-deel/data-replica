view: rpt_product_recommendation_ab_test {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_onboarding.rpt_product_recommendation_ab_test
   -- if prod -- analytics.dbt_onboarding.rpt_product_recommendation_ab_test
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:06/12/24;;
## Updated date:06/12/24;;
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
    primary_key: yes
    sql: ${TABLE}.unique_key ;;
    description: "unique key for the table row, composed of organization id and product"
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
  }

  dimension: product {
    type: string
    sql: ${TABLE}.product ;;
    description: "the product that was activated"
  }

  dimension: has_clicked {
    type: yesno
    sql: ${TABLE}.has_clicked ;;
    description: "If a user has clicked on the recommendation"
  }

  dimension: has_adopted {
    type: yesno
    sql: ${TABLE}.has_adopted ;;
    description: "If the product was adopted by the org"
  }

  dimension: has_conversion {
    type: yesno
    sql: ${TABLE}.has_conversion ;;
    description: "If the product was adopted by the organization after a user viewed and clicked on a recommendation"
  }

  dimension_group: first_seen {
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
    sql: ${TABLE}.first_seen ;;
    description: "The time an org user first saw a recommendation"
  }

  dimension_group: last_seen {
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
    sql: ${TABLE}.last_seen ;;
    description: "Last time a user saw a recommendation"
  }

  dimension: number_views {
    type: number
    sql: ${TABLE}.number_views ;;
    description: "number of times a user has viewed a recommendation"
  }

  dimension_group: first_clicked {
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
    sql: ${TABLE}.first_clicked ;;
    description: "The time an org user first clicked on the recommendation"
  }

  dimension_group: last_clicked {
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
    sql: ${TABLE}.last_clicked ;;
    description: "Last time a user clicked on the recommendation"
  }

  dimension: number_clicks {
    type: number
    sql: ${TABLE}.number_clicks ;;
    description: "number of times a user has clicked on a recommendation"
  }

  dimension_group: product_adoption {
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
    description: "the date the product was activated"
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
