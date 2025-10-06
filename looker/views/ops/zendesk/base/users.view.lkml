
view: users {
  sql_table_name:
    -- if dev -- dev_analytics.zendesk.zendesk_support_deel__users
    -- if prod -- analytics.zendesk.zendesk_support_deel__users
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:12/14/21;;
## Updated date:12/14/24;;
## Description:' 'Users base model;;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: id {
    primary_key: yes
    type: number
    sql: ${TABLE}.user_id ;;
    description: "User ID. Automatically assigned upon creation"
  }

  dimension: active {
    type: yesno
    sql: ${TABLE}.is_active ;;
    description: "False if user has been deleted"
  }

  dimension: is_profile_tagged_in_admin_as_vip_eor {
    label: "Is User 'VIP EOR'?"
    group_label: "Admin Profile"
    type: yesno
    sql: ${TABLE}.is_profile_tagged_in_admin_as_vip_eor ;;
    description: "True if user profile is tagged in admin as 'VIP EOR'"
  }

  dimension: is_profile_tagged_in_admin_as_expedite {
    label: "Is User 'Expedite'?"
    group_label: "Admin Profile"
    type: yesno
    sql: ${TABLE}.is_profile_tagged_in_admin_as_expedite ;;
    description: "Indicates whether the Deel profile or contract linked to the ZD user email is tagged as Expedite"
  }

  dimension_group: created {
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
    sql: ${TABLE}.created_at ;;
    description: "The time the user was created"
  }

  dimension: user_age {
    group_label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} Details"
    label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} Age"
    description: "User Age"
    type: number
    sql: ${TABLE}.user_age ;;
  }

  dimension: agent_department {
    label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} Department"
    group_label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} Org Chart"
    type: string
    sql: ${TABLE}.assignee_department ;;
    description: "Agent Deparment defined in the Deel platform"
  }

  dimension: agent_direct_manager_email {
    label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} Direct Manager Email"
    group_label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} Org Chart"
    type: string
    sql: ${TABLE}.assignee_direct_manager_email ;;
    description: "Direct Manager email defined in the Deel platform"
  }

  dimension: agent_direct_manager_name {
    label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} Direct Manager Name"
    group_label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} Org Chart"
    type: string
    sql: ${TABLE}.assignee_direct_manager_name ;;
    description: "Direct Manager Name defined in the Deel platform"
  }

  dimension: email {
    group_label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} Details"
    label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} Email"
    type: string
    sql: ${TABLE}.email ;;
    description: "The user's primary email address. *Writeable on create only. On update, a secondary email is added."
  }

 dimension_group: last_login {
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
   sql: ${TABLE}.last_login_at ;;
   description: "The last time the user signed in to Zendesk Support"
 }

  dimension: name {
    group_label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} Details"
    label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} Name"
    type: string
    sql: ${TABLE}.name ;;
    description: "The user's name"
  }

 dimension: organization_id {
   type: number
   # hidden: yes
   sql: ${TABLE}.organization_id ;;
   description: "The ID of the user's organization. If the user has more than one organization memberships, the ID of the user's default organization"
 }

  dimension: role {
    type: string
    sql: ${TABLE}.role ;;
    description: "The user's role. Possible values are 'end-user', 'agent', or 'admin'"
  }

 dimension: suspended {
   type: yesno
   sql: ${TABLE}.is_suspended ;;
   description: "If the agent is suspended."
 }

  dimension_group: updated {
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
    sql: ${TABLE}.updated_at ;;
    description: "The time the user was last updated"
  }

 dimension: profile_type {
    group_label: "Admin Profile"
    type: string
    sql: ${TABLE}.PROFILE_TYPE ;;
    description: "The user's profile type in Admin Integration, matched by email"
 }

  dimension: profile_type_list {
    group_label: "Admin Profile"
    type: string
    sql: ${TABLE}.profile_type_list ;;
    description: "The list of profile types linked to this user in Admin Integration, matched by email"
  }

  dimension: worker_type {
    group_label: "Admin Profile"
    type: string
    sql: ${TABLE}.worker_type ;;
    description: "The user's worker type in Admin Integration, matched by email"
  }

  dimension: profile_organization_id {
    group_label: "Admin Profile"
    type: number
    # hidden: yes
    sql: ${TABLE}.profile_organization_id ;;
    description: "The ID of the user's organization in Postgres."
  }

  dimension: user_organization_name {
    type: string
    sql: ${TABLE}.ORGANIZATION_NAME ;;
    description: "The user's organization name in Admin Integration, matched by email"
  }

  dimension: support_team {
    type: string
    sql: ${TABLE}.SUPPORT_TEAM_LEAD ;;
    description: "Agents CX Support Team"
  }

  dimension: pod_affiliation {
    type: string
    sql: ${TABLE}.POD_AFFILIATION ;;
    description: "Agents CX POD Team"
  }

  dimension: time_zone {
    type: string
    group_label: "Timezone"
    sql: ${TABLE}.time_zone ;;
    description: "Agents CX Work Time Zone from Zendesk: city only"
  }

  dimension: iana_standard_timezone {
    hidden: yes
    type: string
    group_label: "Timezone"
    sql: ${TABLE}.iana_standard_timezone ;;
    description: "Agents CX Work Time Zone from Zendesk: Country/City format. Can be used for timezone conversions."
  }

  dimension: slack_user_timezone {
    hidden: yes
    type: string
    group_label: "Timezone"
    sql: ${TABLE}.slack_user_timezone ;;
    description: "Timezone of the user as set in Slack: Country/City format. Can be used for timezone conversions."
  }

  dimension: slack_user_utc_offset_hours {
    type: number
    group_label: "Timezone"
    sql: ${TABLE}.slack_user_utc_offset_hours ;;
    description: "Number of hours +/- UTC the user is in, based on Slack timezone."
  }

  dimension_group: agent_cohort_week {
    type: time
    sql: ${TABLE}.agent_cohort ;;
    description: "The week the Agent cohort started"
  }

  dimension_group: agent_cohort_starting_flag {
    type: time
    sql: ${TABLE}.agent_cohort_starting_flag ;;
    description: "4 weeks after the Agent cohort started"
  }

    dimension_group: employee_start_date {
    type: time
    hidden: yes
    sql: ${TABLE}.employee_start_date ;;
    description: "Employee Start Date coming from EOR contract"
  }
}
