view: fact_deel_engine_rules {
  label: "fact_deel_engine_rules"
  sql_table_name:
    -- if dev -- dev_analytics.deel_engine.fact_deel_engine_rules
    -- if prod -- analytics.deel_engine.fact_deel_engine_rules
    ;;


##################
#---VIEW ADMIN---#
##################

#{

## Owner:Joao Ducatti ;;
## Created date: 27-oct-23;;
## Updated date: 23-jan-24;;
## Description: 'View model for insights about deel engine rules';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      rule_name,
      rule_type,
      country_code,
      status,
      is_latest_version
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: rule_id {
    type: string
    primary_key: yes
    group_label: "IDs"
    sql: ${TABLE}.rule_id ;;
    description: "Identifier of the rule table PK"
  }

  dimension: rule_type_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.rule_type_id ;;
    description: "Rule Type Identifier table PK"
  }

  dimension: last_updated_by_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.last_updated_by_id ;;
    description: "Profile identifier of last update"
  }

  dimension: rule_name {
    type: string
    group_label: "Rule Information"
    sql: ${TABLE}.rule_name ;;
    description: "Name of the rule displayed on UI"
  }

  dimension: rule_type {
    type: string
    group_label: "Rule Information"
    sql: ${TABLE}.rule_type ;;
    description: "Name of the rule displayed on UI"
  }

  dimension: code {
    type: string
    group_label: "Rule Information"
    sql: ${TABLE}.code ;;
    description: "Rule code"
  }

  dimension: country_code {
    type: string
    group_label: "Rule Information"
    sql: ${TABLE}.country_code ;;
    description: "Country code of the rule"
  }

  dimension: currency {
    type: string
    group_label: "Rule Information"
    sql: ${TABLE}.currency ;;
    description: "Rule currency"
  }

  dimension: status {
    type: string
    group_label: "Rule Information"
    sql: ${TABLE}.status ;;
    description: "Rule status"
  }

  dimension: version {
    type: number
    group_label: "Rule Information"
    sql: ${TABLE}.version ;;
    description: "Rule version"
  }

  dimension: is_latest_version {
    type: yesno
    group_label: "Rule Information"
    sql: ${TABLE}.is_latest_version ;;
    description: "Is this rule instance the latest version"
  }

  dimension: is_migrated_to_engine {
    type: yesno
    group_label: "Rule Information"
    sql: ${TABLE}.is_migrated_to_engine ;;
    description: "Is this rule migrated to Deel Engine from another source?"
  }

  dimension: last_rule_updated_by_email {
    type: string
    group_label: "Rule Information"
    sql: ${TABLE}.last_rule_updated_by_email ;;
    description: "Profile email of the person who last updated the rule"
  }


  dimension_group: created_at {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_at ;;
    description: "Rule creation date"
  }

  dimension_group: updated_at {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.updated_at ;;
    description: "Rule last updated date"
  }

  dimension_group: activated_at {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.activated_at ;;
    description: "Timestamp of when the rule got activated by the scheduled task"
  }

  dimension_group: archived_at {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.archived_at ;;
    description: "Timestamp of when the rule got archived by the scheduled task or on Admin UI"
  }

  dimension_group: effective_at {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.effective_at ;;
    description: "Start date of rule being in effect in UTC with offset"
  }

  dimension: user_types {
    type: string
    group_label: "Rule Information"
    sql: ${TABLE}.user_types ;;
    description: "User types rule can be applied to"
  }

  dimension: region_codes {
    type: string
    group_label: "Rule Information"
    sql: ${TABLE}.region_codes ;;
    description: "Rule’s regions"
  }

  dimension: notes {
    type: string
    group_label: "Rule Information"
    sql: ${TABLE}.notes ;;
    description: "Outputs’ notes"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    label: "Count of Rules"
    group_label: "Rule Metrics"
    description: "Count of distinct rules"
    type: count
    drill_fields: [detail*]
  }

  measure: count_rule_type {
    description: "Count of distinct rule types"
    group_label: "Rule Metrics"
    type: count_distinct
    sql: ${rule_type_id} ;;
    drill_fields: [detail*]
  }

#}

}
