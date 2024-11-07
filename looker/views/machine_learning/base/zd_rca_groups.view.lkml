view: zd_rca_groups {
  sql_table_name:
  -- if dev -- dev_analytics.dbt_machine_learning.zd_rca_groups
  -- if prod -- analytics.dbt_machine_learning.zd_rca_groups
  ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JULIEN_DENES' ;;
## Created date:02/14/23;;
## Updated date:02/14/24;;
## Description:' 'This is a WIP to try and cluster tickets within a root cause to detect exactly the problem.;;

#}


##################
#------SETS------#
##################

#{


  # Explore cluster's tickets (temp)
  set: group_details {
    fields: [tickets.id, tickets.last_chat_load_root_cause,
      group, group_summary, keywords.problem_statement]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: ticket_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.ticket_id ;;
    description: "Ticket identifier"
  }

  dimension: group_id {
    type: string
    sql: ${TABLE}.group_id ;;
    description: "Group ID of the ticket for this period (hashed for uniqueness)"
    link: {
      label: "Explore cluster"
      url: "/explore/zendesk/tickets?fields=rca_groups.group_details*&f[rca_groups.group_id]={{ value }}"
    }
  }

  dimension: group {
    type: string
    sql: ${TABLE}.group ;;
    description: "Group number of the ticket for this period"
  }

  dimension: group_summary {
    type: string
    sql: ${TABLE}.group_summary ;;
    description: "Summary of the group"
  }

  dimension_group: analysed_month {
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
    sql: ${TABLE}.analysed_month ;;
    description: "Month of analysis (clusters are computed on tickets for the 60 days preceding this date)"
  }

  dimension_group: saved {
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
    sql: ${TABLE}.saved_at ;;
    description: "Time at which clusters were computed"
  }


#}

##################
#---MEASURES---  #
##################

#{

  measure: count {
    type: count
    drill_fields: []
  }

#}

}
