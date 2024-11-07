include: "/looker/views/dbt_jira/base/fact_jira_sprints_history.view.lkml"

view: +fact_jira_sprints_history {


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:12/14/23;;
## Updated date:12/14/23;;

#}

##################
#------SETS------#
##################

#{
  set: sprint_detail {
    fields: [fact_jira_issues.jira_issue_link, fact_jira_issues.created_day_date, fact_jira_issues.status_name,fact_jira_issues.status_category, fact_jira_issues.priority,fact_jira_issues.issue_category,fact_jira_issues.team_handling, fact_jira_issues.assignee,fact_jira_issues.issue_type, fact_jira_issues.project_name, fact_jira_issues.issue_summary ]
  }
#}

########################
#------DIMENSIONS------#
########################

#{

  dimension: is_closed_in_sprint {
    type: yesno
    sql: ${TABLE}.issue_sprint_status_closed = 'Closed'   ;;
    description: "Is true if issue was closed in sprint"
  }

  dimension: is_open_in_sprint {
    type: yesno
    sql: ${TABLE}.issue_sprint_status_open = 'Open'   ;;
    description: "Is true if issue was open in sprint"
  }

  dimension: is_created_in_sprint {
    type: yesno
    sql: ${TABLE}.issue_sprint_status_created" = 'Created'  ;;
    description: "Is true if issue was created in sprint"
  }

  dimension: is_issue_last_sprint {
    type: yesno
    sql: ${TABLE}.sprint_name_or_current = true   ;;
    description: "Is true if issue was closed in this sprint"
  }

  dimension: gm_status_beginning_sprint {
    type: string
    sql: case
          when ${status_beginning_sprint} in ('Open', 'Not Started', 'Reopened') then 'To Do'
          when ${status_beginning_sprint} in ('Blocked', 'QA Blocked') then 'Blocked'
          when ${status_beginning_sprint} in ('In Progress', 'In  Progress', 'In discovery', 'In Design') then 'In Progress'
          when ${status_beginning_sprint} = 'Resolved on Branch' then 'In Testing'
          when ${status_beginning_sprint} in ('Resolved', 'In Review') then 'In Review'
          when ${status_beginning_sprint} in ('Done', 'Closed') then 'Released'
          else ${status_beginning_sprint}
         end
    ;;
    group_label: "Mobility Metrics"
    description: "What status was the issue at the beginning of the first day of the sprint for the mobility team"
  }

  dimension: gm_status_end_sprint {
    type: string
    sql: case
          when ${status_end_sprint} in ('Open', 'Not Started', 'Reopened') then 'To Do'
          when ${status_end_sprint} in ('Blocked', 'QA Blocked') then 'Blocked'
          when ${status_end_sprint} in ('In Progress', 'In  Progress', 'In discovery', 'In Design') then 'In Progress'
          when ${status_end_sprint} = 'Resolved on Branch' then 'In Testing'
          when ${status_end_sprint} in ('Resolved', 'In Review') then 'In Review'
          when ${status_end_sprint} in ('Done', 'Closed') then 'Released'
          else ${status_end_sprint}
         end
    ;;
    group_label: "Mobility Metrics"
    description: "What status was the issue at the end of the last day of the sprint for the mobility team"
  }




#}

##################
#---MEASURES---#
##################

#{
  measure: count {
    type: count
    drill_fields: [sprint_detail*]
    description: "Count Issues status by sprint"
  }

  measure: number_of_open_issues {
    type: count

    filters: {
      field: is_open_in_sprint
      value: "yes"
    }
    drill_fields: [sprint_detail*]
    description: "Counts open JIRA Issues in sprint"
  }

  measure: number_of_created_issues {
    type: count

    filters: {
      field: is_created_in_sprint
      value: "yes"
    }
    drill_fields: [sprint_detail*]
    description: "Counts created JIRA Issues in sprint"
  }

  measure: number_of_closed_issues {
    type: count

    filters: {
      field: is_closed_in_sprint
      value: "yes"
    }
    drill_fields: [sprint_detail*]
    description: "Counts closed JIRA Issues in sprint"
  }

  measure: distinct_issues {
    type: count_distinct
    sql: ${issue_id} ;;
    drill_fields: [sprint_detail*]
    description: "Counts distinct Issues"
  }

  measure: total_story_points {
    type: sum
    sql: ${fact_jira_issues.story_points} ;;
    drill_fields: [sprint_detail*]
    description: "Sums story points"
  }

  measure: total_story_points_csdev {
    type: sum
    sql:
        case
            when ${fact_jira_issues.project_key} in ('CD') then ${fact_jira_issues.story_points}
            when (${fact_jira_issues.project_key} in ('OSHD') and  ${fact_jira_issues.ops_service_help_desk_subgroup} in ('TechOps - Product Bug Reporting & Technical Operations Request')) then ${fact_jira_issues.story_points}
            else 0
        end;;
       ##field: fact_jira_issues.project_name
      #value: "CS-DEV"
      drill_fields: [sprint_detail*]
      description: "Sums CS DEV story points"
    }

    measure: total_story_points_csdev_bugs {
      type: sum
      sql: ${fact_jira_issues.story_points} ;;
      filters: {
        field: fact_jira_issues.is_cs_dev_bug
        value: "Yes"
      }
      drill_fields: [sprint_detail*]
      description: "Sums CS DEV Bugs story points"
    }


    measure: cs_dev_story_points_rate {
      type: number
      value_format: "0.0%"
      sql: ${total_story_points_csdev}* 1.0 /NULLIF(${count},0) ;;
      drill_fields: [sprint_detail*]
      description: " CS DEV story points rate"
    }

    measure: cs_dev_production_bugs_story_points_rate {
      type: number
      value_format: "0.0%"
      sql: ${total_story_points_csdev_bugs}* 1.0 /NULLIF(${count},0) ;;
      drill_fields: [sprint_detail*]
      description: " CS DEV Production Bugs story points rate"
    }

    measure: total_story_points_created {
      type: sum
      filters: {
        field: is_created_in_sprint
        value: "yes"
      }
      sql: ${fact_jira_issues.story_points} ;;
      drill_fields: [sprint_detail*]
      description: " Sums story points Created in Sprint"
    }

    measure: total_story_points_open {
      type: sum
      filters: {
        field: is_open_in_sprint
        value: "yes"
      }
      sql: ${fact_jira_issues.story_points} ;;
      drill_fields: [sprint_detail*]
      description: " Sums story points Open in Sprint"
    }

    measure: total_story_points_closed {
      type: sum
      filters: {
        field: is_closed_in_sprint
        value: "yes"
      }
      sql: ${fact_jira_issues.story_points} ;;
      drill_fields: [sprint_detail*]
      description: " Sums story points Closed in Sprint"
    }

    measure: closed_vs_open_rate {
      type: number
      value_format: "0.0%"
      sql: ${number_of_closed_issues}/NULLIF(${number_of_open_issues},0) ;;
      drill_fields: [sprint_detail*]
      description: " Closed vs Open Issues Rate"
    }


##### Mobility Engineering Measures #####


  measure: gm_number_of_issues_taken {
    type: count_distinct
    sql: case when ${gm_status_beginning_sprint} in ('To Do', 'Blocked', 'In Progress') then ${issue_id} end ;;
    drill_fields: [sprint_detail*]
    description: "Counts Jira Issues taken into the Sprint"
    group_label: "Mobility Metrics"
  }

  measure: gm_number_of_issues_closed {
    type: count_distinct
    sql: case when ${gm_status_beginning_sprint} not in ('In Testing', 'In Review', 'Ready to Deploy', 'Released') and ${gm_status_end_sprint} in ('In Testing', 'In Review', 'Ready to Deploy', 'Released') then ${issue_id} end ;;
    drill_fields: [sprint_detail*]
    description: "Counts Jira Issues closed during the Sprint"
    group_label: "Mobility Metrics"
  }

  measure: gm_number_of_points_taken {
    type: sum
    sql: case when ${gm_status_beginning_sprint} in ('To Do', 'Blocked', 'In Progress') then ${fact_jira_issues.story_points} end ;;
    drill_fields: [sprint_detail*]
    description: "Sum of pints taken into the Sprint"
    group_label: "Mobility Metrics"
  }

  measure: gm_number_of_points_closed {
    type: sum
    sql: case when ${gm_status_beginning_sprint} not in ('In Testing', 'In Review', 'Ready to Deploy', 'Released') and ${gm_status_end_sprint} in ('In Testing', 'In Review', 'Ready to Deploy', 'Released') then ${fact_jira_issues.story_points} end ;;
    drill_fields: [sprint_detail*]
    description: "Sum of Points closed during the Sprint"
    group_label: "Mobility Metrics"
  }

  measure: gm_closed_vs_open_ticket_rate {
    type: number
    value_format: "0.0%"
    sql: div0(${gm_number_of_issues_closed}, ${gm_number_of_issues_taken}) ;;
    drill_fields: [sprint_detail*]
    description: "Closed vs Open Issues Rate"
    group_label: "Mobility Metrics"
  }

  measure: gm_closed_vs_open_points_rate {
    type: number
    value_format: "0.0%"
    sql: div0(${gm_number_of_points_closed}, ${gm_number_of_points_taken}) ;;
    drill_fields: [sprint_detail*]
    description: "Closed vs Open Points Rate"
    group_label: "Mobility Metrics"
  }

#}
}
