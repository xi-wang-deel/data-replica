view: zd_jira_links {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_zendesk_support.zendesk_support_deel__jira_links
    -- if prod -- analytics.dbt_zendesk_support.zendesk_support_deel__jira_links
    ;;
##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:12/14/21;;
## Updated date:12/14/24;;
## Description:' 'JIRA linked to tickets base model;;

#}

##################
#------SETS------#
##################

#{

  set: jira_detail {
    fields: [ zendesk_ticket_id_link, jira_issue_link]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: ticket_id {
    type: number
    hidden: yes
    primary_key: yes
    sql: ${TABLE}.ticket_id ;;
  }

  dimension: zendesk_ticket_id_link {
    type: number
    sql: ${ticket_id} ;;
    html: <a href="https://letsdeel.zendesk.com/agent/tickets/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.zendesk.com" height=16 width=16> {{ value }}</a> ;;
    label: "Zendesk Ticket ID"
  }

  dimension: jira_issue_id {
    hidden: yes
    sql: ${TABLE}.jira_issue_id ;;
  }

  dimension: jira_issue_key {
    hidden: yes
    sql: ${TABLE}.jira_issue_key ;;
  }

  dimension: jira_issue_link {
    type: string
    sql: ${TABLE}.jira_issue_key  ;;
    html: <a href="http://letsdeel.atlassian.net/browse/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.atlassian.com" height=16 width=16> {{ value }}</a> ;;
    label: "Jira Ticket ID"
  }

  dimension_group: jira_link_created_at {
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
    sql: ${TABLE}.jira_link_created_at ;;
    description: "Time the Jira Ticket was linked in ZDt"
  }

  dimension_group: jira_link_updated_at {
    type: time
    hidden: yes
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.jira_link_updated_at ;;
    description: "Time the Jira Ticket was updated in ZDt"
  }

#}


##################
#---MEASURES---  #
##################

#{

  measure: count_jira_linked_tickets {
    type: count
    drill_fields: [jira_detail*]
  }

#}

}
