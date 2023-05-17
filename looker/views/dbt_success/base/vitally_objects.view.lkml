view: vitally_objects {
  sql_table_name: "DBT_SUCCESS"."CS_LEADERBOARD"
    ;;

  dimension: vitally_object_id {
    label: "Object ID"
    group_label: "Object Dimensions"
    description: "ID per note or task object. Matching ID in Vitally UI."
    primary_key: yes
    type: string
    sql: ${TABLE}."VITALLY_OBJECT_ID" ;;
  }

  dimension: assignee_email {
    group_label: "Assignee Dimensions"
    description: "The email of the Admin"
    type: string
    sql: ${TABLE}."ASSIGNEE_EMAIL" ;;
  }

  dimension: is_organization_churned_vitally {
    group_label: "Organization Dimensions"
    description: "TRUE if organization has a churned_at value present"
    type: yesno
    sql: ${TABLE}."IS_ORGANIZATION_CHURNED_VITALLY" ;;
  }

  dimension: is_qbr_declined {
    group_label: "Object Dimensions"
    description: "TRUE if the business review note has a value of true for custom field, vitally.custom.declinedQbrMeeting"
    type: yesno
    sql: ${TABLE}."IS_QBR_DECLINED" = true ;;
  }

  dimension: assignee_name {
    group_label: "Assignee Dimensions"
    description: "The full name of the Admin"
    type: string
    sql: ${TABLE}."ASSIGNEE_NAME" ;;
  }

  dimension: category_id {
    group_label: "Category Dimensions"
    description: "Category ID of a note or task "
    type: string
    sql: ${TABLE}."CATEGORY_ID" ;;
  }

  dimension: category_name {
    group_label: "Category Dimensions"
    description: "Category Name of a note or task"
    type: string
    sql: ${TABLE}."CATEGORY_NAME" ;;
  }

  dimension_group: completed {
    group_label: "Object Dates"
    description: "Completion date of a note or task. For notes, we utilize the note date as the completed date."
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
    description: "Returns TRUE if there completed date is present for a task or note."
    type: yesno
    sql: ${completed_date} is not null ;;
  }

  dimension_group: created {
    group_label: "Object Dates"
    description: "Creation date of a note or task."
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
    description: "The text body of the object, may include HTML"
    label: "Object Description"
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
  }

  dimension: false_handoff_reason {
    group_label: "Object Dimensions"
    description: "String value pulled from the vitally.custom.falseHandoffReason field in Vitally"
    type: string
    sql: ${TABLE}."FALSE_HANDOFF_REASON" ;;
  }

  dimension: is_category_deel_hr {
    group_label: "Object Dimensions"
    description: "Returns TRUE where vitally object has category ID - e4e0f624-752d-44bc-8967-d922ae3bf369"
    type: yesno
    sql: ${category_id} = 'e4e0f624-752d-44bc-8967-d922ae3bf369' ;;
  }

  dimension_group: due {
    group_label: "Object Dates"
    description: "Due date of a note or task"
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
    description: "Deel's unique ID for the account"
    type: string
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: project_name {
    group_label: "Object Dimensions"
    description: "Extracted title to the task's project"
    type: string
    sql: ${TABLE}."PROJECT_NAME" ;;
  }

  dimension: health_score {
    group_label: "Organization Dimensions"
    description: "The account's current health score (0-10)"
    type: string
    sql: ${TABLE}."HEALTH_SCORE" ;;
  }

  dimension: number_of_eors {
    group_label: "Object Dimensions"
    description: "Forecasted EORs to off-board, pulled from the vitally.custom.ofEoRsMovingToEntity field in Vitally"
    type: string
    sql: ${TABLE}."NUMBER_OF_EORS" ;;
  }

  dimension: offboarding_date {
    group_label: "Object Dates"
    description: "Date value pulled from the vitally.custom.offBoardingDate field in Vitally"
    type: date
    sql: ${TABLE}."OFFBOARDING_DATE" ;;
  }

  dimension: is_offboarded_in_last_30d {
    group_label: "Object Dimensions"
    description: "Returns TRUE when offboarding date field is between last 30 days from current date."
    type: yesno
    sql: ${offboarding_date} <= current_date() and ${offboarding_date} >= current_date() - interval '30 days' ;;
  }

  dimension: tags {
    group_label: "Object Dimensions"
    label: "Object Tags"
    description: "An array of string tags to associate to the note"
    type: string
    sql: ${TABLE}."TAGS" ;;
  }

  dimension: title {
    group_label: "Object Dimensions"
    description: "The subject or title of the object"
    label: "Object Title"
    type: string
    sql: ${TABLE}."TITLE" ;;
  }

  dimension: type {
    group_label: "Object Dimensions"
    label: "Object Type"
    description: "Type of object, including notes and tasks."
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

  dimension: onboarding_status {
    group_label: "Onboarding Dimensions"
    description: "Status field for onboarding pulled from the vitally.custom.onboardingComplete field in Vitally"
    type: string
    sql: ${TABLE}."ONBOARDING_STATUS" ;;
  }

  dimension: is_onboarding_abandoned {
    group_label: "Onboarding Dimensions"
    description: "Boolean field pulled from the custom vitally.custom.onboardingAbandonment field in vitally"
    type: yesno
    sql: ${TABLE}."IS_ONBOARDING_ABANDONED" ;;
  }

  dimension: is_onboarding_abandonment_addressable {
    group_label: "Onboarding Dimensions"
    description: "Boolean field pulled from the custom vitally.custom.onboardingAbandonmentAddressable field in vitally"
    type: yesno
    sql: ${TABLE}."IS_ONBOARDING_ABANDONMENT_ADDRESSABLE" ;;
  }

  dimension: onboarding_abandonment_date {
    group_label: "Onboarding Dimensions"
    description: "Date input pulled from the vitally.custom.onboardingAbandonmentDate field in Vitally"
    type: date
    sql: ${TABLE}."ONBOARDING_ABANDONMENT_DATE" ;;
  }

  dimension: has_csm_received_in_last_30d {
    group_label: "Organization Dimensions"
    description: "TRUE if last_csm_message_received_at is within the last 30 days"
    type: yesno
    sql: ${TABLE}."HAS_CSM_RECEIVED_IN_LAST_30D" ;;
  }

  dimension: has_csm_sent_in_last_30d {
    group_label: "Organization Dimensions"
    description: "TRUE if last_csm_message_sent_at is within the last 30 days"
    type: yesno
    sql: ${TABLE}."HAS_CSM_SENT_IN_LAST_30D" ;;
  }

  dimension: obm_assigned_date {
    group_label: "Onboarding Dimensions"
    description: "Date that the OBM was assigned to the account (cloned from the OBM Date Assigned field)"
    type: date
    sql: ${TABLE}."OBM_ASSIGNED_DATE" ;;
  }

  dimension: onboarding_complete_date {
    group_label: "Onboarding Dimensions"
    description: "Date input pulled from the vitally.custom.onboardingCompleteDate field in Vitally"
    type: date
    sql: ${TABLE}."ONBOARDING_COMPLETE_DATE" ;;
  }

  dimension: last_csm_message_sent_date {
    group_label: "Organization Dimensions"
    description: "Timestamp that a CSM last sent a message to the account (cloned from the CSM Last Sent Message field)"
    type: date
    sql: ${TABLE}."LAST_CSM_MESSAGE_SENT_AT" ;;
  }

  dimension: last_csm_message_received_date {
    group_label: "Organization Dimensions"
    description: "Timestamp that a CSM last received a message to the account (cloned from the CSM Last Received Message field)"
    type: date
    sql: ${TABLE}."LAST_CSM_MESSAGE_RECEIVED_AT" ;;
  }

  dimension: onboarding_check_list_completed_at {
    group_label: "Onboarding Dimensions"
    description: "Datetime for when all steps on the platform onboarding checklist are completed."
    type: date_time
    sql: ${TABLE}."ONBOARDING_CHECK_LIST_COMPLETED_AT" ;;
  }

  dimension: vitally_link {
    group_label: "Object Dimensions"
    label: "Object Link"
    description: "External link to view the object in the Vitally UI"
    type: string
    sql: ${TABLE}."VITALLY_LINK" ;;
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
    description: "OBM email pulled from the sfdc.OBMManagerEmail_fx__c field"
    type: string
    sql: ${TABLE}."OBM_MANAGER_EMAIL" ;;
  }


  dimension: handoff_tier {
    group_label: "Onboarding Dimensions"
    description: "Status field for onboarding pulled from the vitally.custom.onboardingComplete field in Vitally"
    type: string
    sql: ${TABLE}."HANDOFF_TIER" ;;
  }


  dimension: cs_customer_tier {
    group_label: "Organization Dimensions"
    description: "Tier value captured in the sfdc.CS_Customer_Tier__c field"
    type: string
    sql: ${TABLE}."CS_CUSTOMER_TIER" ;;
  }


  dimension: leaderboard_type {
    description: "Type of leaderboard record, based on sub-department in salesforce. Either csm or obm value."
    type: string
    sql: ${TABLE}."LEADERBOARD_TYPE" ;;
  }

  dimension: is_current_assignment {
    group_label: "Organization Dimensions"
    description: "Returns TRUE where the assignee email value matches either the current CSM or OBM email. Using the SF_CSM_EMAIL and the sfdc.Onboarding_Manager_Account_Owner__r.Email field."
    type: yesno
    sql: ${TABLE}."IS_CURRENT_ASSIGNMENT" ;;
  }

}
