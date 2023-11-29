view: sections {

  sql_table_name: "DBT_PLAYVOX"."PV_SECTIONS"  ;;

  dimension: zendesk_ticket_id {
    type: number
    hidden:  yes
    group_label: "Sections"
    sql: ${TABLE}."ZENDESK_TICKET_ID" ;;
  }

  dimension: ZD_ticket_link {
    type: number
    group_label: "Sections"
    sql: ${zendesk_ticket_id} ;;
    hidden: no
    html: <a href="https://letsdeel.zendesk.com/agent/tickets/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.zendesk.com" height=16 width=16> {{ value }}</a> ;;
  }

  dimension: evaluation_id {
    type: number
    hidden: yes
    group_label: "Sections"
    sql: ${TABLE}."EVALUATION_ID" ;;
  }

  dimension: scorecard_id {
    type: string
    hidden: yes
    group_label: "Sections"
    sql: ${TABLE}."SCORECARD_ID" ;;
  }

  dimension: section_key {
    type: string
    hidden: yes
    primary_key: yes
    group_label: "Sections"
    sql: ${TABLE}."SECTION_KEY" ;;
  }

  dimension: section_id {
    hidden:  yes
    type: string
    group_label: "Sections"
    sql: ${TABLE}."SECTION_ID" ;;
  }

  dimension: section_name {
    type: string
    group_label: "Sections"
    sql: ${TABLE}."SECTION_NAME" ;;
  }

  dimension: section_max_score {
    type: number
    group_label: "Sections"
    sql: ${TABLE}."SECTION_MAX_SCORE" ;;
  }

  dimension: section_overall_score {
    type: string
    group_label: "Sections"
    sql: ${TABLE}."SECTION_OVERALL_SCORE" ;;
  }

  dimension: section_performance_percentage {
    type: number
    value_format: "0.00%"
    group_label: "Sections"
    sql: ${TABLE}."SECTION_PERFORMANCE_PERCENTAGE" ;;
  }

  dimension: section_feedback {
    type: string
    group_label: "Sections"
    sql: ${TABLE}."SECTION_FEEDBACK" ;;
  }


  ######### CUSTOM DIMENSIONS ################

  ######### MEASURES ################

  #measure: count {
  #  type: count
    #group_label: "Sections"
  #  drill_fields: [detail*]
  #}

  measure: avg_score_per_section {
    type: average
    precision: 2
    value_format: "0.0"
    #group_label: "Sections"
    sql: ${section_overall_score};;
    drill_fields: [detail*]
  }

  measure: avg_performance_per_section {
    type: average
    precision: 2
    value_format: "0.0"
    #group_label: "Sections"
    sql: ${section_performance_percentage};;
    drill_fields: [detail*]
  }


  ######### SETS ################

  set: detail {
    fields: [ZD_ticket_link, evaluations.agent_name, evaluations.workload_name, evaluations.team_leader_name, evaluations.team_name, section_name, section_overall_score, section_performance_percentage ]

  }



}
