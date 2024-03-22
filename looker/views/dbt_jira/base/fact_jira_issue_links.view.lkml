view: fact_jira_issue_links {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_jira.fact_jira_issue_links
    -- if prod -- analytics.dbt_jira.fact_jira_issue_links
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:12/14/23;;
## Updated date:12/14/23;;
## Description:" This model stores the relationship between different JIRA ISSUES. Issues can be linked through several type of relationships (i.e; blocks , relates to, is cloned by, split from, must be completed after, clones, is implemented by, must be completed with, implements, reviews). Linked Issues can belong to different Projects or Boards.";;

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


  dimension: issue_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.issue_id ;;
    description: "Is the Database Unique Identifier for each JIRA Issue."
  }

  dimension: related_issue_id {
    type: number
    sql: ${TABLE}.related_issue_id ;;
    description: "ID of the Issue that's related to the primary Issue"
  }

  dimension: relationship {
    type: string
    sql: ${TABLE}.relationship ;;
    description: "Relationship between the primary issue and the related issue"
  }

  dimension: related_issue_key {
    type: string
    html: <a href="http://letsdeel.atlassian.net/browse/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.atlassian.com" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.related_issue_key ;;
    description: "Key of the related issue"
  }

  dimension: related_issue_summary {
    type: string
    sql: ${TABLE}.related_issue_summary ;;
    description: "Summary of the related issue"
  }

  dimension: related_issue_project_key {
    type: string
    sql: ${TABLE}.related_issue_project_key ;;
    description: "Project Key of the related issue"
  }

##################
#----MEASURES----#
##################

#{

  measure: count {
    type: count
    drill_fields: []
    description: "Count Aggregation - Counts each row in a group"
  }


#}

}
