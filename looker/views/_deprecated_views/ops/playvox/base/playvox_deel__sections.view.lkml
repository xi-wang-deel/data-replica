#view: playvox_deel__sections {
#  sql_table_name:
#    -- if dev -- @{dev_DATABASE}.@{playvox_SCHEMA}..playvox_deel__sections
#    -- if prod -- @{prod_DATABASE}.@{playvox_SCHEMA}..playvox_deel__sections
#    ;;
#
###################
##---VIEW ADMIN---#
###################
#
##{
#
### Owner:'JAVIER_GAMBOA' ;;
### Created date:11/03/21;;
### Updated date:11/03/23;;
### Description:' Table with Playvox sections aggregated table. ';;
#
##}
#
#
#
###################
##---DIMENSIONS---#
###################
#
##{
#
#  dimension: evaluation_id {
#    type: number
#    hidden: yes
#    group_label: "Sections"
#    sql: ${TABLE}."EVALUATION_ID" ;;
#  }
#
#  dimension: scorecard_id {
#    type: string
#    hidden: yes
#    group_label: "Sections"
#    sql: ${TABLE}."SCORECARD_ID" ;;
#  }
#
#  dimension: section_key {
#    type: string
#    hidden: yes
#    primary_key: yes
#    group_label: "Sections"
#    sql: ${TABLE}."SECTION_KEY" ;;
#  }
#
#  dimension: section_id {
#    hidden:  yes
#    type: string
#    group_label: "Sections"
#    sql: ${TABLE}."SECTION_ID" ;;
#  }
#
#  dimension: section_name {
#    group_label: "Sections"
#    type: string
#    sql: ${TABLE}.section_name ;;
#    description: "Section Name"
#  }
#
#  dimension: section_aggregated_feedback {
#    group_label: "Sections"
#    type: string
#    sql: ${TABLE}.section_aggregated_feedback ;;
#    description: "Section Aggregated feedback"
#  }
#
#  dimension: section_max_score {
#    group_label: "Sections"
#    type: number
#    sql: ${TABLE}.section_max_score ;;
#    description: "Scorecard Maximum possible Score"
#  }
#
#  dimension: section_overall_score {
#    group_label: "Sections"
#    type: string
#    sql: ${TABLE}.section_overall_score ;;
#    description: "Answer Value"
#  }
#
#  dimension: section_performance_percentage {
#    group_label: "Sections"
#    label: "Section Performance"
#    type: number
#    value_format: "0.00%"
#    sql: ${TABLE}.section_performance_percentage ;;
#    description: "Answer Value"
#  }
#
##}
#
#
#
#}
#
