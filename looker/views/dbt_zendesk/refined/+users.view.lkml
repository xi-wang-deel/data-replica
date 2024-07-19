include: "/looker/views/dbt_zendesk/base/users.view.lkml"
view: +users {


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:12/14/21;;
## Updated date:12/14/24;;
## Description:' 'Users Model Extended;;

#}

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [
      id,
      name,
      organizations.name,
      organizations.id,
      groups_members.count,
      organizations_member.count,
      tickets_comment.count,
      tickets_field_history.count,
      tickets_tag_history.count
    ]
  }

#}

##################
#---PARAMETERS---#
##################

#{

  filter: name_select {
    type: string
  }

  dimension: name_vs_everyone {
    type: string
    sql:  CASE WHEN ${name} = {% parameter name_select %} THEN ${name}
               ELSE 'Everyone Else'
               END;;
  }

  dimension: output_name_select {
    type: string
    sql: {% parameter name_select %} ;;
  }

  # Dummy fields added so that a single dashboard can be used to filter by 3 different user types
  dimension: name_dummy1 {
    type: string
    hidden: yes
    sql: ${TABLE}.name ;;
  }

  dimension: name_dummy2 {
    type: string
    hidden: yes
    sql: ${TABLE}.name ;;
  }

  dimension: standard_timezone {
    group_label: "Timezone"
    type: string
    sql: coalesce(${slack_user_timezone}, ${iana_standard_timezone}, 'Etc/UTC') ;;
    description: "Timezone of user: taken from Slack if applicable, otherwise from ZD user, otherwise 'Etc/UTC'"
  }


#}

##################
#---DIMENSIONS---#
##################

#{
  dimension: is_agent {
    type: yesno
    sql: ${organization_id} = 360477782178 and ${profile_type} not in ('client');;
  }

  dimension: support_agent_name {
    type: string
    sql: case
            when ${TABLE}."POD_AFFILIATION" is not null
            or  ${TABLE}."POD_AFFILIATION" is not null
            then ${name} end;;
    description: "CX Agents Name - This dimension displays only agents that have a POD assigned by CX in Zendesk"
  }

  dimension_group: agent_cohort_week_number {
    type: duration
    intervals: [week]
    sql_start: ${agent_cohort_starting_flag_raw};;
    sql_end: ${tickets.created_raw};;
    description: "The week age between the Agent finished Oboarding and the tickets creation"
  }

  dimension_group: employee_age {
    type: duration
    intervals: [day,week, month,year]
    sql_start: ${employee_start_date_raw};;
    sql_end: current_date();;
    description: "Time since the EOR employee start date"
  }

  dimension_group: time_between_employee_start_date_and_ticket_created {
    type: duration
    intervals: [day,week, month,year]
    sql_start: ${employee_start_date_raw};;
    sql_end: ${tickets.created_raw};;
    description: "Time between the EOR employee start date & Ticket Creation"
  }
#}

##################
#---MEASURES---  #
##################

#{

  measure: count {
    type: count
    drill_fields: [detail*]
  }

#}
   }
