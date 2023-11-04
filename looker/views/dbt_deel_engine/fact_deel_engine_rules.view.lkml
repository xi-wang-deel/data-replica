view: fact_deel_engine_rules {
  sql_table_name: dbt_deel_engine.fact_deel_engine_rules ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'CHARLES_VERRELL' ;;
## Created date:10/27/23;;
## Updated date:10/27/23;;
## Description:

    ##Data Owner: Charlie Verrell, EOR Data team

    ##Slack Channel ID: C05C6K760TA

    ##DEV Owner: Deel Enginer and EOR Contract Management Dev

    ##This fact model is for analytics consumption regarding deel engine rules;;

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

  dimension: rule_id {
    primary_key: yes
    type: string
    sql: ${TABLE}.rule_id ;;
    description: "Identifier of the rule table PK"
  }

  dimension: rule_type_id {
    type: string
    sql: ${TABLE}.rule_type_id ;;
    description: "Rule Type Identifier table PK"
  }

  dimension: last_updated_by_id {
    type: number
    sql: ${TABLE}.last_updated_by_id ;;
    description: "Profile identifier of last update"
  }

  dimension: rule_name {
    type: string
    sql: ${TABLE}.rule_name ;;
    description: "Name of the rule displayed on UI"
  }

  dimension: rule_type {
    type: string
    sql: ${TABLE}.rule_type ;;
    description: "Name of the rule displayed on UI"
  }

  dimension: code {
    type: string
    sql: ${TABLE}.code ;;
    description: "Rule code"
  }

  dimension: country_code {
    type: string
    sql: ${TABLE}.country_code ;;
    description: "Country code of the rule"
  }

  dimension: currency {
    type: string
    sql: ${TABLE}.currency ;;
    description: "Rule currency"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "Rule status"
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
    description: "Time rule was created"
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
    description: "Time rule was updated"
  }

  dimension: user_types {
    type: string
    sql: ${TABLE}.user_types ;;
    description: "User types rule can be applied to"
  }

  dimension: region_codes {
    type: string
    sql: ${TABLE}.region_codes ;;
    description: "Rule’s regions"
  }

  dimension: notes {
    type: string
    sql: ${TABLE}.notes ;;
    description: "Output notes"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_rules {
    description: "Number of rules"
    type: count_distinct
    drill_fields: [detail*]
    sql: ${rule_id} ;;
  }

  measure: count_rule_types {
    description: "Number of rule types"
    type: count_distinct
    drill_fields: [detail*]
    sql: ${rule_type_id};;
  }

#}

}
