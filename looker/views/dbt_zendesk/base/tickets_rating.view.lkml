#include: "tickets_rating.view.lkml"
#
#
#view: tickets_rating {
#  sql_table_name: dbt_zendesk_support.zendesk_support_deel__satisfaction_rating ;;
#
## dimension: id {
##   hidden: yes
##   primary_key: yes
##   sql: ${TABLE}.id ;;
## }
#
#  dimension: id_direct_link {
#    type: number
#    primary_key: yes
#    sql: ${TABLE}.ticket_id ;;
#    hidden: no
#    html: <a href="https://letsdeel.zendesk.com/agent/tickets/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.zendesk.com" height=16 width=16> {{ value }}</a> ;;
#  }
#
#  dimension: score {
#    type: string
#    sql: ${TABLE}.score ;;
#  }
#
#  dimension: agent_scored {
#    type: string
#    sql: ${TABLE}.agent_scored ;;
#  }
#
# #dimension: support_team_lead {
# #  type: string
# #  sql: ${TABLE}.support_team_lead ;;
# #}
#
# #dimension: pod_affiliation {
# #  type: string
# #  sql: ${TABLE}.pod_affiliation ;;
# #}
#
#  dimension_group: updated {
#    type: time
#    datatype: timestamp
#    timeframes: [
#      raw,
#      time,
#      date,
#      week,
#      month,
#      quarter,
#      year
#    ]
#    sql: ${TABLE}.created_at ;;
#  }
#
#  dimension: comment {
#    type: string
#    sql: ${TABLE}.comment;;
#  }
#
#  dimension: ticket_id {
#    type: number
#     hidden: yes
#    sql: ${TABLE}.ticket_id ;;
#  }
#
#  measure: count {
#    type: sum
#    sql: case
#          when ${score} is not null then 1
#          else 0
#        end;;
#
#    drill_fields: [response_detail*]
#  }
#
#  measure: count_good {
#    type: sum
#    sql: case
#          when ${score} = 'good' then 1
#          else 0
#        end;;
#    filters: {
#      field: score
#      value: "good"
#    }
#    drill_fields: [response_detail*]
#  }
#
#  measure: good_percentage {
#    type: number
#    value_format: "0.0%"
#    sql: ${count_good}* 1.0 /NULLIF(${count},0) ;;
#    drill_fields: [response_detail*]
#  }
#
#  measure: count_bad {
#    type: sum
#    sql: case
#          when ${score} = 'bad' then 1
#          else 0
#        end;;
#    filters: {
#      field: score
#      value: "bad"
#    }
#    drill_fields: [response_detail*]
#  }
#
#  measure: bad_percentage {
#    type: number
#    value_format: "0.0%"
#    sql: ${count_bad}* 1.0 /NULLIF(${count},0) ;;
#    drill_fields: [response_detail*]
#  }
#
#  set: response_detail {
#    fields: [tickets.ticket_link, tickets.created_date, tickets.status, tickets.via_channel, requester.name, tickets.subject,tickets.hours_to_first_response,tickets.days_to_solve, agent_scored, score, comment]
#  }
#
#
#
#}
#
