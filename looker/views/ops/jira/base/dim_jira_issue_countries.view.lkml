view: dim_jira_issue_countries {
  sql_table_name:
   -- if dev -- dev_analytics.jira.dim_jira_issue_countries
   -- if prod -- analytics.jira.dim_jira_issue_countries
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:09/25/24;;
## Updated date:09/25/24;;
## Description:' The "Dim Jira Issues Countries" table is like a neat list that keeps track of multiselect countries assigned to different tasks or issues in Jira. Each row represents a specific country attached to a Jira issue. This helps you see, at a glance, how many times a particular Country has been used across all your tasks. ';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: issue_id {
    primary_key: yes
    hidden: yes
    type: number
    sql: ${TABLE}.issue_id ;;
    description: "Is the Database Unique Identifier for each JIRA Issue."
  }

  dimension: issue_key {
    hidden: yes
    type: string
    sql: ${TABLE}.issue_key ;;
    html: <a href="http://letsdeel.atlassian.net/browse/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.atlassian.com" height=16 width=16> {{ value }}</a> ;;
    description: "Issue key as display name inside JIRA UI."
  }


  dimension: all_countries_category {
    label: "Field Category"
    group_label: "All Countries - Multiselect"
    type: string
    sql: ${TABLE}.all_countries_category ;;
    description: "Indicates if the country assigned was inserted in 'All Countries - Multiselect - 1' or in 'All Countries - Multiselect - 2'"
  }

  dimension: country {
    label: "Country Selected"
    group_label: "All Countries - Multiselect"
    type: string
    sql: ${TABLE}.country ;;
    description: "Records each Country added to the 'All Countries - Multiselect - 1 & All Countries - Multiselect - 2' field in each JIRA Issue."
  }

  dimension: country_code_alpha_2 {
    label: "Country Code (alpha2)"
    type: string
    sql: ${TABLE}.country_code_alpha_2 ;;
    description: "Two digit country code."
    map_layer_name: countries
  }

#}

}
