view: fact_looker_model_explores {
  sql_table_name:
   -- if dev -- dev_analytics.data_internal.fact_looker_model_explores
   -- if prod -- analytics.data_internal.fact_looker_model_explores
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:06/14/24;;
## Updated date:06/14/24;;
## Description:' This model stores the mapping between active models & the explores its storing.  ';;

#}


##################
#---DIMENSIONS---#
##################

#{

  dimension: pk {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}.pk ;;
    description: "The unique identifier for each entry in the Looker query history."
  }

  dimension: model_name {
    type: string
    sql: ${TABLE}.model_name ;;
    html: <a href="https://deel.cloud.looker.com/projects/deel/files/looker/models/{{ value }}.model.lkml" target="_blank"><img src="https://www.svgrepo.com/show/354012/looker-icon.svg" height=16 width=16> {{ value }}</a> ;;
    description: "This field specifies the name of the Looker model to which the explore belongs. The model name helps in identifying the context and the set of explores, views, and dimensions that are associated with a particular subject area or data source."
  }

  dimension: explore_name {
    type: string
    sql: ${TABLE}.explore_name ;;
    html: <a href="https://deel.cloud.looker.com/projects/deel/files/looker/models/{{ model_name._value }}.model.lkml" target="_blank"><img src="https://www.svgrepo.com/show/354012/looker-icon.svg" height=16 width=16> {{ value }}</a> ;;
    description: "This field indicates the technical name of the Looker explore. It is used internally within Looker to reference the explore in LookML and other configurations. The name should follow consistent naming conventions to ensure clarity and ease of use."
  }

  dimension: explore_label {
    type: string
    sql: ${TABLE}.explore_label ;;
    html: <a href="https://deel.cloud.looker.com/projects/deel/files/looker/models/{{ model_name._value }}.model.lkml" target="_blank"><img src="https://www.svgrepo.com/show/354012/looker-icon.svg" height=16 width=16> {{ value }}</a> ;;
    description: "Specifies the original view from which the field is derived."
  }

  dimension: explore_description {
    label: "Explore Description"
    group_label: "Explore Data Ownership & Documentation"
    type: string
    sql: ${TABLE}.explore_description ;;
    description: "This field contains the description of the Looker explore. It provides an overview of the explore's purpose, the data it contains, and how it can be used for analysis. This description helps users understand the context and significance of the explore."
  }

  dimension: team_owner {
    label: "Explore Data Team Owner"
    group_label: "Explore Data Ownership & Documentation"
    type: string
    sql: ${TABLE}.team_owner ;;
    #html: <a href="https://app.slack.com/client/E06GHJJFD5X/people" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16> {{ value }}</a> ;;
    description: "The slack group address of the data team responsible for the data within the Explore."
  }

  dimension: team_owner_slack_group_id {
    label: "Explore Data Team Owner Slack ID"
    group_label: "Explore Data Ownership & Documentation"
    hidden: yes
    type: string
    sql: ${TABLE}.team_owner_slack_group_id ;;
    description: "The slack group address of the data team responsible for the data within the Explore."
  }


  dimension: data_owner_email {
    label: "Explore Data Owner"
    group_label: "Explore Data Ownership & Documentation"
    type: string
    sql: ${TABLE}.data_owner_email ;;
    html: <a href="https://letsdeel.slack.com/team/{{ data_owner_slack_id._value }}" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16> {{ value }}</a> ;;
    description: "The email address of the data owner responsible for the data within the Explore."
  }

  dimension: data_owner_slack_id {
    label: "Explore Data Owner Slack ID"
    group_label: "Explore Data Ownership & Documentation"
    hidden: yes
    type: string
    sql: ${TABLE}.data_owner_slack_id ;;
    description: "Unique ID of the slack user."
  }

  dimension: explore_wiki {
    label: "Explore Wiki"
    group_label: "Explore Data Ownership & Documentation"
    type: string
    sql: ${TABLE}.explore_wiki ;;
    html: <a href="{{ value }}" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    description: "A link to the wiki page or documentation for the Explore, providing additional context and details."
  }

  dimension: business_owner_email {
    label: "Explore Business Owner"
    group_label: "Explore Data Ownership & Documentation"
    type: string
    sql: ${TABLE}.business_owner_email ;;
    html: <a href="https://letsdeel.slack.com/team/{{ business_owner_slack_id._value }}" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16> {{ value }}</a> ;;
    description: "The email address of the business owner responsible for the Explore."
  }

  dimension: business_owner_slack_id {
    label: "Explore Business Owner Slack ID"
    group_label: "Explore Data Ownership & Documentation"
    hidden: yes
    type: string
    sql: ${TABLE}.business_owner_slack_id ;;
    description: "Unique ID of the slack user."
  }

  dimension: slack_channel {
    label: "Explore Linked Slack Channel"
    group_label: "Explore Data Ownership & Documentation"
    type: string
    sql: ${TABLE}.slack_channel ;;
    html: <a href="https://letsdeel.slack.com/archives/{{ slack_channel_id._value }}" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16> {{ value }}</a> ;;
    description: "This field represents the Slack channel where official communications and change requests regarding this Looker explore take place. It serves as the primary point of contact for discussions related to updates, modifications, and any inquiries concerning the data and its usage within the explore."
  }

  dimension: slack_channel_id {
    label: "Explore Linked Slack Channel ID"
    group_label: "Explore Data Ownership & Documentation"
    hidden: yes
    type: string
    sql: ${TABLE}.slack_channel_id ;;
    description: "Slack Channel Identifier."
  }

  dimension: is_explore_hidden {
    type: yesno
    sql: ${TABLE}.is_explore_hidden ;;
    description: "This field specifies whether the explore is hidden from the Looker UI. If set to true, the explore will not be visible to end-users, which can be useful for internal testing or deprecated explores that should no longer be used."
  }

dimension: is_explore_unused_last_90_days {
type: yesno
sql: ${TABLE}.is_explore_unused_last_90_days ;;
description: "Flags whether all fields in the explore views have been used within Looker reports, dashboards, or queries in the last 90 days"
}

#}


######################################
#------SETS FOR DOCUMENTATION--------#
######################################

#{

  set: documentation_detail {
    fields: [explore_description, explore_wiki, team_owner, team_owner_slack_group_id,  data_owner_email, data_owner_slack_id, business_owner_email, business_owner_slack_id, slack_channel, slack_channel_id]
  }

#}


}
