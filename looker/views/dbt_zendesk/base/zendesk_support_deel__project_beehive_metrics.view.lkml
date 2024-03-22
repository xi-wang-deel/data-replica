view: zendesk_support_deel__project_beehive_metrics {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_zendesk_support.zendesk_support_deel__project_beehive_metrics
    -- if prod -- analytics.dbt_zendesk_support.zendesk_support_deel__project_beehive_metrics
    ;;
##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:01/08/24;;
## Updated date:01/08/24;;
## Description:Temporary View;;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [l1_ticket_link, l2_ticket_link, is_frt_breached, total_number_of_cx_distinct_assignees, total_number_of_cx_distinct_groups,
            hours_to_solve_trt, hours_to_solve_excluding_pending_tpt
    ]
  }

#}

##########################
#------Parameters------  #
##########################

  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }

  dimension: dynamic_timeframe_ticket_created {
    group_label: "CX dimensions"
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${created_at_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${created_at_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${created_at_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${created_at_quarter})
    END ;;
    description: "Dynamic timeframe allowing date agregation in filters - L1 created_at."
  }

##################
#---DIMENSIONS---#
##################

#{

  dimension: l1_root_ticket {
    group_label: "L1"
    hidden: yes
    type: number
    sql: ${TABLE}.l1_root_ticket ;;
    description: "L1 ticket"
  }

  dimension_group: created_at {
    group_label: "L1"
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
    description: "L1 Created At"
  }

  dimension_group: first_response_at {
    group_label: "L1"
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
    sql: ${TABLE}.first_response_at ;;
    description: "L1 FRT"
  }

  dimension_group: last_solved_at {
    group_label: "L1"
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
    sql: ${TABLE}.last_solved_at ;;
    description: "L1 last Solved at timestamp"
  }

  dimension: pending_status_duration_hours {
    group_label: "L1"
    type: number
    sql: ${TABLE}.pending_status_duration_hours ;;
    description: "L1 hours spent on pending status"
  }

  dimension: seconds_to_first_response {
    group_label: "L1"
    hidden: yes
    type: number
    sql: ${TABLE}.seconds_to_first_response ;;
    description: ""
  }

  dimension: minutes_seconds_to_first_response {
    group_label: "L1"
    type: number
    value_format: "[hh]:mm:ss"
    sql: ${seconds_to_first_response} / 86400.0 ;;
    description: "L1 Time between ticket creation & FRT"
  }

  dimension: is_l1_frt_breached {
    group_label: "L1"
    type: yesno
    sql: ${TABLE}.is_l1_frt_breached ;;
    description: "True if L1 FRT custom calculation considers this ticket as breached (chats 2m /emails 8hs)"
  }

  dimension: number_of_cx_distinct_assignees {
    group_label: "L1"
    type: number
    sql: ${TABLE}.number_of_cx_distinct_assignees ;;
    description: "L1 number of distinct CX assignees"
  }

  dimension: number_of_cx_distinct_groups {
    group_label: "L1"
    type: number
    sql: ${TABLE}.number_of_cx_distinct_groups ;;
    description: "L1 number of distinct CX Groups"
  }

  dimension: l2_country_ticket {
    group_label: "L2"
    hidden: yes
    type: number
    sql: ${TABLE}.l2_country_ticket ;;
    description: ""
  }

  dimension_group: l2_last_solved_at {
    group_label: "L2"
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
    sql: ${TABLE}.l2_last_solved_at ;;
    description: "L1 last Solved at timestamp"
  }

  dimension: l2_pending_status_duration_hours {
    group_label: "L2"
    type: number
    sql: ${TABLE}.l2_pending_status_duration_hours ;;
    description: "L2 hours spent on pending status"
  }

  dimension: l2_has_tag_frt_is_breached {
    group_label: "L2"
    type: yesno
    sql: ${TABLE}.l2_has_tag_frt_is_breached ;;
    description: "True if L2 ticket has the SLA breach tags: ('frt_is_breached', 'notify_control_1')"
  }

  dimension: l2_number_of_cx_distinct_assignees {
    group_label: "L2"
    type: number
    sql: ${TABLE}.l2_number_of_cx_distinct_assignees ;;
    description: "L2 number of distinct CX assignees"
  }

  dimension: l2_number_of_cx_distinct_groups {
    group_label: "L2"
    type: number
    sql: ${TABLE}.l2_number_of_cx_distinct_groups ;;
    description: "L2 number of distinct CX Groups"
  }

  dimension: l1_ticket_link {
    group_label: "L1"
    type: number
    sql: ${l1_root_ticket} ;;
    html: <a href="https://letsdeel.zendesk.com/agent/tickets/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.zendesk.com" height=16 width=16> {{ value }}</a> ;;
    description: "Hyperlink to view L1 ticket in Zendesk"
  }

  dimension: l2_ticket_link {
    group_label: "L2"
    type: number
    sql: ${l2_country_ticket} ;;
    html: <a href="https://letsdeel.zendesk.com/agent/tickets/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.zendesk.com" height=16 width=16> {{ value }}</a> ;;
    description: "Hyperlink to view L2 Country ticket in Zendesk"
  }

  dimension: total_number_of_cx_distinct_assignees {
    group_label: "Beehive"
    type: number
    sql: ${TABLE}.total_number_of_cx_distinct_assignees ;;
    description: "L1+L2 number of distinct CX Assignees"
  }

  dimension: total_number_of_cx_distinct_groups {
    group_label: "Beehive"
    type: number
    sql: ${TABLE}.total_number_of_cx_distinct_groups ;;
    description: "L1+L2 number of distinct CX Groups"
  }

  dimension: hours_to_solve_trt {
    label: "Hs to Solve (TRT)"
    group_label: "Beehive"
    type: number
    sql: ${TABLE}.hours_to_solve_trt ;;
    description: "Total Resolution time: time from L1 created until L2 solved"
  }

  dimension: minutes_to_solve_trt {
    label: "Minutes to Solve (TRT)"
    group_label: "Beehive"
    type: number
    sql: ${TABLE}.minutes_to_solve_trt ;;
    description: "Total Resolution time: time from L1 created until L2 solved"
  }

  dimension: hours_to_solve_excluding_pending_tpt {
    label: "Hs to Solve w/o Pending (TPT)"
    group_label: "Beehive"
    type: number
    sql: ${TABLE}.hours_to_solve_excluding_pending_tpt ;;
    description: "Total Processing Time: time from creation until L2 solved (withouth considering Pending Status)"
  }

  dimension: minutes_to_solve_excluding_pending_tpt {
    label: "Minutes to Solve w/o Pending (TPT)"
    group_label: "Beehive"
    type: number
    sql: ${hours_to_solve_excluding_pending_tpt}*60 ;;
    description: "Total Processing Time: time from creation until L2 solved (withouth considering Pending Status)"
  }

  dimension: is_frt_breached {
    group_label: "Beehive"
    type: yesno
    sql: ${TABLE}.is_frt_breached ;;
    description: "True if L1 or L2 are flagged as FRT breached"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    label: "Count"
    group_label: "Beehive"
    type: count
    drill_fields: [detail*]
  }

  measure: count_frt_breached {
    type: count_distinct
    label: "Count FRT breached (CX L1 & L2)"
    group_label: "Beehive"
    value_format: "0"
    filters: [is_frt_breached: "Yes"]
    sql: case when ${is_frt_breached} = 'Yes' then ${l1_root_ticket} end;;
    drill_fields: [detail*]
    description: "Total L1+l2 combined tickets where first response was breached"
  }

  measure: pct_frt_breached {
    type: number
    label: "% FRT Breached (CX L1 & L2)"
    group_label: "Beehive"
    value_format: "0.00\%"
    sql: ${count_frt_breached}/ nullif(${count}, 0) * 100;;
    drill_fields: [detail*]
    description: "Percentage L1+l2 combined tickets where first response was breached"
  }

  measure: average_total_number_of_cx_distinct_assignees {
    group_label: "CX L1 & L2 Distinct Assignees"
    type: average
    sql: ${total_number_of_cx_distinct_assignees} ;;
    value_format_name: decimal_2
    drill_fields: [detail*]
    description: "Average total Cx assignees combining L1+l2 Country tickets"
  }

  measure: median_total_number_of_cx_distinct_assignees {
    group_label: "CX L1 & L2 Distinct Assignees"
    type: median
    sql: ${total_number_of_cx_distinct_assignees} ;;
    drill_fields: [detail*]
    description: "Median total Cx assignees combining L1+l2 Country tickets"
  }

  measure: total_number_of_cx_distinct_assignees_p90 {
    type: percentile
    percentile: 90
    group_label: "CX L1 & L2 Distinct Assignees"
    label: "p90 Total number of CX Distinct Assignees"
    sql: ${total_number_of_cx_distinct_assignees};;
    drill_fields: [detail*]
    description: "90 percentile of total number of cx assignees"
  }

  measure: average_total_number_of_cx_distinct_groups {
    group_label: "CX L1 & L2 Distinct Groups"
    type: average
    sql: ${total_number_of_cx_distinct_groups} ;;
    value_format_name: decimal_2
    drill_fields: [detail*]
    description: "Average total Cx Groups combining L1+l2 Country tickets"
  }

  measure: median_total_number_of_cx_distinct_groups {
    group_label: "CX L1 & L2 Distinct Groups"
    type: median
    sql: ${total_number_of_cx_distinct_groups} ;;
    drill_fields: [detail*]
    description: "Median total Cx Groups combining L1+l2 Country tickets"
  }

  measure: total_number_of_cx_distinct_groups_p90 {
    type: percentile
    percentile: 90
    group_label: "CX L1 & L2 Distinct Groups"
    label: "p90 Total number of CX Distinct Groups"
    sql: ${total_number_of_cx_distinct_groups};;
    drill_fields: [detail*]
    description: "90 percentile of total number of cx assignees"
  }

  measure: average_hours_to_solve_trt {
    label: "Average Hs to Solve (TRT)"
    group_label: "CX L1 & L2 TRT"
    type: average
    sql: ${hours_to_solve_trt} ;;
    value_format_name: decimal_2
    drill_fields: [detail*]
    description: "Average Total Resolution Time combining L1+l2 Country tickets"
  }

  measure: median_hours_to_solve_trt {
    label: "Median Hs to Solve (TRT)"
    group_label: "CX L1 & L2 TRT"
    type: median
    sql: ${hours_to_solve_trt} ;;
    drill_fields: [detail*]
    description: "Median Total Resolution Time combining L1+l2 Country tickets"
  }

  measure: hours_to_solve_trt_p90 {
    type: percentile
    percentile: 90
    label: "p90 Hs to Solve (TRT)"
    group_label: "CX L1 & L2 TRT"
    sql: ${hours_to_solve_trt};;
    drill_fields: [detail*]
    description: "90 percentile of Total Resolution Time"
  }

  measure: average_minutes_to_solve_trt {
    label: "Average Minutes to Solve (TRT)"
    group_label: "CX L1 & L2 TRT"
    type: average
    sql: ${minutes_to_solve_trt} ;;
    value_format_name: decimal_2
    drill_fields: [detail*]
    description: "Average Total Resolution Time combining L1+l2 Country tickets"
  }

  measure: median_minutes_to_solve_trt {
    label: "Median Minutes to Solve (TRT)"
    group_label: "CX L1 & L2 TRT"
    type: median
    sql: ${minutes_to_solve_trt} ;;
    drill_fields: [detail*]
    description: "Median Total Resolution Time combining L1+l2 Country tickets"
  }

  measure: minutes_to_solve_trt_p90 {
    type: percentile
    percentile: 90
    label: "p90 Minutes to Solve (TRT)"
    group_label: "CX L1 & L2 TRT"
    sql: ${minutes_to_solve_trt};;
    drill_fields: [detail*]
    description: "90 percentile of Total Resolution Time"
  }

  measure: average_hours_to_solve_excluding_pending_tpt {
    label: "Average Hs to Solve w/o Pending (TPT)"
    group_label: "CX L1 & L2 TPT"
    type: average
    sql: ${hours_to_solve_excluding_pending_tpt} ;;
    value_format_name: decimal_2
    drill_fields: [detail*]
    description: "Average Total Processing Time combining L1+l2 Country tickets"
  }

  measure: median_hours_to_solve_excluding_pending_tpt {
    label: "Median Hs to Solve w/o Pending (TPT)"
    group_label: "CX L1 & L2 TPT"
    type: median
    sql: ${hours_to_solve_excluding_pending_tpt} ;;
    drill_fields: [detail*]
    description: "Median Total Processing Time combining L1+l2 Country tickets"
  }

  measure: hours_to_solve_excluding_pending_tpt_p90 {
    type: percentile
    percentile: 90
    label: "p90 Hs to Solve w/o Pending (TPT)"
    group_label: "CX L1 & L2 TPT"
    sql: ${hours_to_solve_excluding_pending_tpt};;
    drill_fields: [detail*]
    description: "90 percentile of Total Processing Time"
  }

  measure: average_minutes_to_solve_excluding_pending_tpt {
    label: "Average minutes to Solve w/o Pending (TPT)"
    group_label: "CX L1 & L2 TPT"
    type: average
    sql: ${minutes_to_solve_excluding_pending_tpt} ;;
    value_format_name: decimal_2
    drill_fields: [detail*]
    description: "Average Total Processing Time combining L1+l2 Country tickets"
  }

  measure: median_minutes_to_solve_excluding_pending_tpt {
    label: "Median Minutes to Solve w/o Pending (TPT)"
    group_label: "CX L1 & L2 TPT"
    type: median
    sql: ${minutes_to_solve_excluding_pending_tpt} ;;
    drill_fields: [detail*]
    description: "Median Total Processing Time combining L1+l2 Country tickets"
  }

  measure: minutes_to_solve_excluding_pending_tpt_p90 {
    type: percentile
    percentile: 90
    label: "p90 Minutes to Solve w/o Pending (TPT)"
    group_label: "CX L1 & L2 TPT"
    sql: ${minutes_to_solve_trt};;
    drill_fields: [detail*]
    description: "90 percentile of Total Processing Time"
  }

#}

}
