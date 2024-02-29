include: "/looker/views/dbt_zendesk/base/tickets_comment.view.lkml"

view: +tickets_comment {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:12/14/21;;
## Updated date:12/14/24;;
## Description:' 'Tickets Comment Extended;;

#}

##################
#------SETS------#
##################

#{


#}

##################
#---DIMENSIONS---#
##################

#{

#}

##################
#---MEASURES---  #
##################

#{
  measure: count {
    type: count
    drill_fields: [id, users.id, users.custom_lead_or_contact_first_name, users.name, tickets.id]
  }

  measure: days_since_last_comment {
    type: number
    sql: datediff(hour, max(${created_time}), current_timestamp())/24;;
    value_format: "0.0"
  }

  measure: hours_since_last_comment {
    type: number
    sql: datediff(minute, max(${created_time}), current_timestamp())/60 ;;
    value_format: "0.0"
  }

  measure: days_since_last_agent_comment {
    type: number
    sql: datediff(hour, max(case when ${comment_author} = 'Agent' then ${created_time} end), current_timestamp())/24;;
    value_format: "0.0"
  }

  measure: days_since_last_ex_agent_comment {
    type: number
    sql: datediff(hour, max(case when ${comment_author} = 'Agent' then ${created_time} end), current_timestamp())/24;;
    value_format: "0.0"
  }

  measure: days_since_last_requester_comment {
    type: number
    sql: datediff(hour, max(case when ${comment_author} = 'Requester' then ${created_time} end), current_timestamp())/24;;
    value_format: "0.0"
  }

#}

  }
