include: "users.view.lkml"


view: users {
  sql_table_name: dbt_zendesk_support.zendesk_support_deel__users ;;

  ### Field descriptions source: https://developer.zendesk.com/rest_api/docs/support/users

  # Comparitor Logic
  filter: name_select {
    type: string
  }



############ DIMENSIONS ###############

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

  dimension: alias {
    type: string
    sql: ${TABLE}.alias ;;
    description: "An alias displayed to end users"
  }

  dimension: authenticity_token {
    type: string
    sql: ${TABLE}.authenticity_token ;;
  }

  dimension: chat_only {
    type: yesno
    sql: ${TABLE}.is_chat_only ;;
    description: "Whether or not the user is a chat-only agent"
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

# dimension_group: User_age {
#   description: "User Age Duration"
#   type: duration
#   sql_end: CURRENT_TIMESTAMP ;;
#   sql_start: ${created_raw} ;;
# }

  dimension: user_age {
    description: "User Age"
    type: number
    sql: ${TABLE}.user_age ;;
  }

  dimension: agent_department {
    label: "Agent Department"
    group_label: "Deel Org Chart"
    type: string
    sql: ${TABLE}.assignee_department ;;
    description: "Agent Deparment defined in the Deel platform"
  }

  dimension: agent_direct_manager_email {
    label: "Agent Direct Manager Email"
    group_label: "Deel Org Chart"
    type: string
    sql: ${TABLE}.assignee_direct_manager_email ;;
    description: "Direct Manager email defined in the Deel platform"
  }

  dimension: agent_direct_manager_name {
    label: "Agent Direct Manager Name"
    group_label: "Deel Org Chart"
    type: string
    sql: ${TABLE}.assignee_direct_manager_name ;;
    description: "Direct Manager Name defined in the Deel platform"
  }

 #dimension: custom_lead_or_contact_first_name {
  #  type: string
  #  sql: ${TABLE}.custom_lead_or_contact_first_name ;;
  #}

  dimension: custom_role_id {
    type: number
    sql: ${TABLE}.custom_role_id ;;
  }

  dimension: details {
    type: string
    sql: ${TABLE}.details ;;
    description: "Any details stored about a user"
  }

  dimension: email {
    type: string
    sql: ${TABLE}.email ;;
    description: "The user's primary email address. *Writeable on create only. On update, a secondary email is added."
  }

  dimension: external_id {
    type: string
    sql: ${TABLE}.external_id ;;
    description: "A unique identifier from another system. The API treats the id as case insensitive. Example: ian1 and Ian1 are the same user"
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

  dimension: locale {
    type: string
    sql: ${TABLE}.locale ;;
    description: "The user's locale. A BCP-47 compliant tag for the locale. "
  }

  dimension: locale_id {
    type: number
    sql: ${TABLE}.locale_id ;;
    description: "The user's language identifier"
  }

  dimension: moderator {
    type: yesno
    sql: ${TABLE}.is_moderator ;;
    description: "Designates whether the user has forum moderation capabilities"
  }

  dimension: name {
    type: string
    sql: ${TABLE}.name ;;
    description: "The user's name"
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
# -------------------------------
# -------------------------------

  dimension: notes {
    type: string
    sql: ${TABLE}.notes ;;
    description: "Any notes stored about the user"
  }

  dimension: only_private_comments {
    type: yesno
    sql: ${TABLE}.has_only_private_comments ;;
    description: "True if the user can only create private comments"
  }

  dimension: organization_id {
    type: number
    # hidden: yes
    sql: ${TABLE}.organization_id ;;
    description: "The ID of the user's organization. If the user has more than one organization memberships, the ID of the user's default organization"
  }

  dimension: phone {
    type: string
    sql: ${TABLE}.phone ;;
    description: "The user's primary phone number."
  }

  dimension: remote_photo_url {
    type: string
    sql: ${TABLE}.remote_photo_url ;;
  }

  dimension: restricted_agent {
    type: yesno
    sql: ${TABLE}.is_restricted_agent ;;
    description: "If the agent has any restrictions; false for admins and unrestricted agents, true for other agents"
  }

  dimension: role {
    type: string
    sql: ${TABLE}.role ;;
    description: "The user's role. Possible values are 'end-user', 'agent', or 'admin'"
  }

  dimension: shared {
    type: yesno
    sql: ${TABLE}.is_shared ;;
    description: "If the user is shared from a different Zendesk Support instance."
  }

  dimension: shared_agent {
    type: yesno
    sql: ${TABLE}.is_shared_agent ;;
    description: "If the user is a shared agent from a different Zendesk Support instance."
  }

  dimension: signature {
    type: string
    sql: ${TABLE}.signature ;;
    description: "The user's signature. Only agents and admins can have signatures"
  }

  dimension: suspended {
    type: yesno
    sql: ${TABLE}.is_suspended ;;
    description: "If the agent is suspended."
  }

  dimension: ticket_restriction {
    type: string
    sql: ${TABLE}.ticket_restriction ;;
    description: "Specifies which tickets the user has access to. Possible values are: 'organization', 'groups', 'assigned', 'requested', null"
  }

  dimension: two_factor_auth_enabled {
    type: yesno
    sql: ${TABLE}.has_two_factor_auth_enabled ;;
    description: "If two factor authentication is enabled."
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

  dimension: url {
    type: string
    sql: ${TABLE}.url ;;
    description: "The user's API url"
  }

  dimension: verified {
    type: yesno
    sql: ${TABLE}.is_verified ;;
    description: "False if the user's primary identity is not verified."
  }

  dimension: is_agent {
    type: yesno
    sql: ${organization_id} = 360477782178 and ${profile_type} not in ('client');;
  }

 dimension: profile_type {
   type: string
   sql: ${TABLE}.PROFILE_TYPE ;;
   description: "The user's profile type in Admin Integration, matched by email"
 }

  dimension: profile_organization_id {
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

  dimension: support_agent_name {
    type: string
    sql: case
            when ${TABLE}."POD_AFFILIATION" is not null
            or  ${TABLE}."POD_AFFILIATION" is not null
            then ${name} end;;
    description: "CX Agents Name - This dimension displays only agents that have a POD assigned by CX in Zendesk"
  }

  dimension: time_zone {
    type: string
    sql: ${TABLE}.IANA_TIME_ZONE ;;
    description: "Agents CX Work Time Zone"
  }

  dimension_group: agent_cohort_week {
    type: time
    sql: ${TABLE}.agent_cohort ;;
    description: "The week the Agent cohort started"
  }

  dimension_group: agent_cohort_week_number {
    type: duration
    intervals: [week]
    sql_start: ${agent_cohort_starting_flag_raw};;
    sql_end: ${tickets.created_raw};;
    description: "The week age between the Agent finished Oboarding and the tickets creation"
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

  ############ MEASURES ###############


  measure: count {
    type: count
    drill_fields: [detail*]
  }


  # ----- Sets of fields for drilling ------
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
}
