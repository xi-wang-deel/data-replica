view: fact_deel_engine_rule_outputs {
  label: "fact_deel_engine_rule_outputs"
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_engine.fact_deel_engine_rule_outputs
    -- if prod -- analytics.dbt_deel_engine.fact_deel_engine_rule_outputs
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Joao Ducatti ;;
## Created date: 22-jan-2024;;
## Updated date: 22-jan-2024;;
## Description: 'View with records of deel engine rule outputs';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      definition_id,
      rule_id,
      type_id,
      rule_output_definition_name
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: rule_output_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.rule_output_id ;;
    description: "Table PK"
  }

  dimension: definition_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.definition_id ;;
    description: "Reference to the output''s definition"
  }

  dimension: rule_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.rule_id ;;
    description: "Reference to the rule"
  }

  dimension: type_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.type_id ;;
    description: "Rule''s type the output definition belongs to"
  }

  dimension: rule_output_value {
    type: string
    group_label: "Rule Output Information"
    sql: ${TABLE}.rule_output_value ;;
    description: "Output''s default value definied during creation flow"
  }

  dimension: rule_output_value_is_through_deel {
    type: yesno
    group_label: "Rule Output Information"
    sql: ${TABLE}.rule_output_value = 'Yes, through Deel' ;;
    description: "Output value = yes, through Deel"
  }

  dimension: rule_output_value_is_not_permitted {
    type: yesno
    group_label: "Rule Output Information"
    sql: ${TABLE}.rule_output_value = 'Not Permitted' ;;
    description: "Output value = not permitted"
  }

  dimension: rule_output_definition_name {
    type: string
    group_label: "Rule Output Information"
    sql: ${TABLE}.rule_output_definition_name ;;
    description: "Reference to the parent output definition"
  }

  dimension: rule_output_definition_label {
    type: string
    group_label: "Rule Output Information"
    sql: ${TABLE}.rule_output_definition_label ;;
    description: "Label of output definition to display on UI"
  }

  dimension: is_required {
    type: yesno
    group_label: "Rule Output Information"
    sql: ${TABLE}.is_required ;;
    description: "Defines if the output is required or no"
  }

  dimension: is_currency {
    type: yesno
    group_label: "Rule Output Information"
    sql: ${TABLE}.is_currency ;;
    description: "Defines if the output should be amount + currency or no"
  }

  dimension: is_overridable {
    type: yesno
    group_label: "Rule Output Information"
    sql: ${TABLE}.is_overridable ;;
    description: "Defines if the output value could be overwritten by condition"
  }

  dimension_group: rule_output_created_at {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.rule_output_created_at ;;
    description: "Rule output creation date"
  }

  dimension_group: rule_output_updated_at {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.rule_output_updated_at ;;
    description: "Rule output last updated date"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    group_label: "Rule Metrics"
    description: "Count of distinct rule output"
    label: "Count of Rule Outputs"
    type: count
    drill_fields: [detail*]
  }

  measure: count_rule {
    group_label: "Rule Metrics"
    label: "Count of Rules"
    description: "Count of distinct rules"
    type: count_distinct
    sql: ${rule_id} ;;
    drill_fields: [detail*]
  }

#}

}
