view: vitally_objects {
  sql_table_name: "DBT_SUCCESS"."CS_LEADERBOARD"
    ;;

  dimension: vitally_object_id {
    label: "Object ID"
    group_label: "Object Dimensions"
    primary_key: yes
    type: string
    sql: ${TABLE}."VITALLY_OBJECT_ID" ;;
  }

  dimension: assignee_email {
    group_label: "Assignee Dimensions"
    type: string
    sql: ${TABLE}."ASSIGNEE_EMAIL" ;;
  }

  dimension: assignee_report_link{
    group_label: "Assignee Dimensions"
    type: string
    html: See details ;;
    sql: ${TABLE}."ASSIGNEE_EMAIL" ;;
    # link: {
    #   label: "Manager Report"
    #   url: "https://deel.cloud.looker.com/dashboards/1197?Assignee+Email={{ value }}&Analysed+Month={{ _filters['vitally_objects.due_month'] | url_encode }}"
    # }
  }

  dimension: is_organization_churned_vitally {
    group_label: "Organization Dimensions"
    type: yesno
    sql: ${TABLE}."IS_ORGANIZATION_CHURNED_VITALLY" ;;
  }

  dimension: is_qbr_declined {
    group_label: "Object Dimensions"
    type: yesno
    sql: ${TABLE}."IS_QBR_DECLINED" = true ;;
  }

  dimension: assignee_id {
    group_label: "Assignee Dimensions"
    type: string
    sql: ${TABLE}."ASSIGNEE_ID" ;;
  }

  dimension: assignee_name {
    group_label: "Assignee Dimensions"
    type: string
    sql: ${TABLE}."ASSIGNEE_NAME" ;;
  }

  dimension: category_id {
    group_label: "Category Dimensions"
    type: string
    sql: ${TABLE}."CATEGORY_ID" ;;
  }

  dimension: category_name {
    group_label: "Category Dimensions"
    type: string
    sql: ${TABLE}."CATEGORY_NAME" ;;
  }

  dimension_group: completed {
    group_label: "Object Dates"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."COMPLETED_DATE" ;;
  }

  dimension: is_completed {
    group_label: "Object Dimensions"
    type: yesno
    sql: ${completed_date} is not null ;;
  }

  dimension_group: created {
    group_label: "Object Dates"
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension: description {
    group_label: "Object Dimensions"
    label: "Object Description"
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
  }

  dimension: false_handoff_reason {
    group_label: "Object Dimensions"
    type: string
    sql: ${TABLE}."FALSE_HANDOFF_REASON" ;;
  }

  dimension: is_category_deel_hr {
    group_label: "Object Dimensions"
    type: yesno
    sql: ${category_id} = 'e4e0f624-752d-44bc-8967-d922ae3bf369' ;;
  }

  dimension_group: due {
    group_label: "Object Dates"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."DUE_DATE" ;;
  }

  dimension: is_overdue {
    group_label: "Object Dimensions"
    description: "Shows TRUE if due date is prior to current date and object is not completed."
    type: yesno
    sql:  ${due_date} < current_date() and ${is_completed} = 'No';;
  }

  dimension: organization_id {
    group_label: "Organization Dimensions"
    type: string
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: last_inbound_message_date {
    group_label: "Organization Dimensions"
    type: date
    sql: ${TABLE}."LAST_INBOUND_MESSAGE_AT" ;;
  }

  dimension: has_responded_in_last_30d {
    group_label: "Organization Dimensions"
    type: yesno
    sql: ${TABLE}."HAS_RESPONDED_IN_LAST_30D" ;;
  }

  dimension: last_outbound_message_date {
    group_label: "Organization Dimensions"
    type: date
    sql: ${TABLE}."LAST_OUTBOUND_MESSAGE_AT" ;;
  }

  dimension: is_contacted_in_last_30d {
    group_label: "Organization Dimensions"
    type: yesno
    sql: ${TABLE}."IS_CONTACTED_IN_LAST_30D" ;;
  }

  dimension: project_name {
    group_label: "Object Dimensions"
    type: string
    sql: ${TABLE}."PROJECT_NAME" ;;
  }

  dimension: health_score {
    group_label: "Organization Dimensions"
    type: string
    sql: ${TABLE}."HEALTH_SCORE" ;;
  }

  dimension: stage {
    group_label: "Object Dimensions"
    type: string
    sql: ${TABLE}."STAGE" ;;
  }

  dimension: number_of_eors {
    group_label: "Object Dimensions"
    type: string
    sql: ${TABLE}."NUMBER_OF_EORS" ;;
  }

  dimension: offboarding_date {
    group_label: "Object Dates"
    type: date
    sql: ${TABLE}."OFFBOARDING_DATE" ;;
  }

  dimension: is_offboarded_in_last_30d {
    group_label: "Object Dimensions"
    type: yesno
    sql: ${offboarding_date} <= current_date() and ${offboarding_date} >= current_date() - interval '30 days' ;;
  }

  dimension: tags {
    group_label: "Object Dimensions"
    label: "Object Tags"
    type: string
    sql: ${TABLE}."TAGS" ;;
  }

  dimension: title {
    group_label: "Object Dimensions"
    label: "Object Title"
    type: string
    sql: ${TABLE}."TITLE" ;;
  }

  dimension: type {
    group_label: "Object Dimensions"
    label: "Object Type"
    description: "String showing is object is task or note."
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

  dimension: onboarding_status {
    group_label: "Onboarding Dimensions"
    type: string
    sql: ${TABLE}."ONBOARDING_STATUS" ;;
  }

  dimension: has_csm_received_in_last_30d {
    group_label: "Organization Dimensions"
    type: yesno
    sql: ${TABLE}."HAS_CSM_RECEIVED_IN_LAST_30D" ;;
  }

  dimension: has_csm_sent_in_last_30d {
    group_label: "Organization Dimensions"
    type: yesno
    sql: ${TABLE}."HAS_CSM_SENT_IN_LAST_30D" ;;
  }

  dimension: obm_assigned_date {
    group_label: "Onboarding Dimensions"
    type: date
    sql: ${TABLE}."OBM_ASSIGNED_DATE" ;;
  }

  dimension: onboarding_complete_date {
    group_label: "Onboarding Dimensions"
    type: date
    sql: ${TABLE}."ONBOARDING_COMPLETE_DATE" ;;
  }

  dimension: last_csm_message_sent_date {
    group_label: "Organization Dimensions"
    type: date
    sql: ${TABLE}."LAST_CSM_MESSAGE_SENT_AT" ;;
  }

  dimension: last_csm_message_received_date {
    group_label: "Organization Dimensions"
    type: date
    sql: ${TABLE}."LAST_CSM_MESSAGE_RECEIVED_AT" ;;
  }

  dimension: vitally_link {
    group_label: "Object Dimensions"
    label: "Object Link"
    description: "External Link to object in Vitally."
    type: string
    sql: ${TABLE}."VITALLY_LINK" ;;
    # html: <p style="color: white; font-weight: bold; background-color: white; font-size:100%; text-align:left"><button><img src="https://findicons.com/files/icons/756/ginux/64/e_mail.png" height=15 width=20><a href="https://google.com"></button></p></a> ;;
    html: <a href="{{value}}"><button style="border: none; background-color: transparent;">Vitally Details</button></a> ;;
  }

  measure: count_vitally_objects {
    description: "Count of unique vitally_objects."
    type: count_distinct
    sql: ${vitally_object_id} ;;
    drill_fields: [vitally_object_id, organization.company_name, type, vitally_link, assignee_name, category_name, title, tags, project_name, created_date, due_date, completed_date]
  }


  dimension: obm_manager_email {
    group_label: "Onboarding Dimensions"
    type: string
    sql: ${TABLE}."OBM_MANAGER_EMAIL" ;;
  }


  dimension: handoff_tier {
    group_label: "Onboarding Dimensions"
    type: string
    sql: ${TABLE}."HANDOFF_TIER" ;;
  }


  dimension: cs_customer_tier {
    group_label: "Organization Dimensions"
    type: string
    sql: ${TABLE}."CS_CUSTOMER_TIER" ;;
  }


  dimension: leaderboard_type {
    type: string
    sql: ${TABLE}."LEADERBOARD_TYPE" ;;
  }

  dimension: is_current_assignment {
    group_label: "Organization Dimensions"
    type: yesno
    sql: ${TABLE}."IS_CURRENT_ASSIGNMENT" ;;
  }

}
