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
            when ${fact_jira_issues.issue_project_key} in ('CD') then ${fact_jira_issues.story_points}
            when (${fact_jira_issues.issue_project_key} in ('OSHD') and  ${fact_jira_issues.OPS_SD_SubCategory} in ('TechOps - Product Bug Reporting & Technical Operations Request')) then ${fact_jira_issues.story_points}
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

#}
}
