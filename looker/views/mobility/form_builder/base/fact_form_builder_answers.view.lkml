access_grant: can_access_pii_data {
  user_attribute: can_access_pii_data
  allowed_values: [ "yes" ]
}

view: fact_form_builder_answers {
  sql_table_name:
   -- if dev -- dev_analytics.deel_form_builder.fact_form_builder_answers
   -- if prod -- analytics.deel_form_builder.fact_form_builder_answers
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:09/25/24;;
## Updated date:09/25/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

dimension: form_answer_id {
  type: string
  sql: ${TABLE}.form_answer_id ;;
  description: "unique Id for the record"
  primary_key: yes
}

dimension: form_submission_id {
  type: string
  sql: ${TABLE}.form_submission_id ;;
  description: "unique id for the record"
}

dimension: form_element_id {
  type: string
  sql: ${TABLE}.form_element_id ;;
  description: "Unique ID for the record"
}

dimension: answer_type {
  type: string
  sql: ${TABLE}.answer_type ;;
  description: "Record Type"
}

dimension: answer {
  type: string
  sql: ${TABLE}.answer ;;
  required_access_grants: [can_access_pii_data]
  description: "Combined answer from all the possible fields"
}

dimension: element_name {
  type: string
  sql: ${TABLE}.element_name ;;
  description: "Name of the element"
}

dimension: element_helper {
  type: string
  sql: ${TABLE}.element_helper ;;
  description: "Additional description for the element"
}

dimension: is_element_required {
  type: yesno
  sql: ${TABLE}.is_element_required ;;
  description: "Boolean for the element being mandatory"
}

  dimension: is_dropdown_answer {
    type: yesno
    sql: ${TABLE}.is_dropdown_answer ;;
    description: "Boolean for the element being a dropdown"
  }

dimension: element_position {
  type: number
  sql: ${TABLE}.element_position ;;
  description: "What position the element takes in the form"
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
  description: "Timestamp for Record Creation"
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
  description: "Timestamp for Record Last Update"
}

measure: number_answers {
  type: count_distinct
  sql: ${form_answer_id} ;;
  description: "Number of distinct answers provided"
}

#}

}
