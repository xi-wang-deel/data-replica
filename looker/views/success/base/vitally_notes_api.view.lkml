view: vitally_notes_api {
  sql_table_name:
    -- if dev -- dev_analytics.customer_success.vitally_notes_api
    -- if prod -- analytics.customer_success.vitally_notes_api
    ;;

  dimension: note_assignee_email {
    description: "The email of the Admin assigned to the note"
    type: string
    sql: ${TABLE}."NOTE_ASSIGNEE_EMAIL" ;;
  }
  dimension: note_assignee_id {
    description: "The ID of the Vitally Admin who is assigned the note"
    type: string
    sql: ${TABLE}."NOTE_ASSIGNEE_ID" ;;
  }
  dimension: note_category_id {
    description: "The ID of the Vitally Note Category the Note belongs to"
    type: string
    sql: ${TABLE}."NOTE_CATEGORY_ID" ;;
  }
  dimension: note_category_name {
    description: "The full name of the Category"
    type: string
    sql: ${TABLE}."NOTE_CATEGORY_NAME" ;;
  }
  dimension_group: note_completed {
    description: "Displays the note_date (due_date) if the note_date is prior to the current date. Under the assumption that notes are rescheduled when incomplete."
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    sql: CAST(${TABLE}."NOTE_COMPLETED_DATE" AS TIMESTAMP_NTZ) ;;
  }
  dimension: note_integrations_recommended {
    description: "List of recommended integrations captured in the vitally.custom.integrationsRecommended field"
    type: string
    sql: ${TABLE}."NOTE_INTEGRATIONS_RECOMMENDED" ;;
  }
  dimension: note_outcome {
    description: "Outcome of collaboration with client captured in the vitally.custom.outcome field"
    type: string
    sql: ${TABLE}."NOTE_OUTCOME" ;;
  }

  dimension: note_saas_drop_reason {
    description: "Reason selected for custom field - vitally.custom.reasonForDropInSaaS"
    type: string
    sql: ${TABLE}.note_saas_drop_reason ;;
  }

  dimension: note_saas_drop_reason_detail {
    description: "Reason details entered into custom field - vitally.custom.detailedReasonDropInSaaSRevenue"
    type: string
    sql: ${TABLE}.note_saas_drop_reason_detail ;;
  }

  dimension_group: note_created {
    description: "Datetime the Note was created"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."NOTE_CREATED_AT" ;;
  }
  dimension: note_description {
    description: "The text body of the object, may include HTML"
    type: string
    sql: ${TABLE}."NOTE_DESCRIPTION" ;;
  }
  dimension: note_due_date {
    description: "The date-time of when the Note was created"
    type: string
    sql: ${TABLE}."NOTE_DUE_DATE" ;;
  }
  dimension: note_false_handoff_reason {
    description: "String value pulled from the vitally.custom.falseHandoffReason field in Vitally"
    type: string
    sql: ${TABLE}."NOTE_FALSE_HANDOFF_REASON" ;;
  }
  dimension: note_id {
    primary_key: yes
    description: "Vitally's unique ID for the Note"
    type: string
    sql: ${TABLE}."NOTE_ID" ;;
  }
  dimension: note_number_of_eors {
    description: "Forecasted EORs to off-board, pulled from the vitally.custom.ofEoRsMovingToEntity field in Vitally"
    type: number
    sql: ${TABLE}."NOTE_NUMBER_OF_EORS" ;;
  }
  dimension_group: note_offboarding {
    description: "Date value pulled from the vitally.custom.offBoardingDate field in Vitally"
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."NOTE_OFFBOARDING_DATE" ;;
  }
  dimension: organization_id {
    description: "Deel's unique ID for the account"
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }
  dimension: note_stage {
    description: "CSQL stage pulled from the vitally.custom.stage field in Vitally"
    type: string
    sql: ${TABLE}."NOTE_STAGE" ;;
  }
  dimension: note_tags {
    description: "An array of string tags to associate to the note"
    type: string
    sql: ${TABLE}."NOTE_TAGS" ;;
  }
  dimension: note_subject {
    description: "The subject or title of the object"
    type: string
    sql: ${TABLE}."NOTE_SUBJECT" ;;
  }
  dimension: note_vitally_link {
    description: "External link to view the object in the Vitally UI"
    type: string
    sql: ${TABLE}."NOTE_VITALLY_LINK" ;;
    link: {
      label: "Vitally Note"
      url: "{{ value }}"
    }
  }
  measure: count_notes {
    description: "Count of note records in the dataset"
    type: count
    drill_fields: [object_details*]
  }

  dimension: is_note_completed {
    description: "Returns TRUE if there completed date is present for a note"
    type: yesno
    sql: ${note_completed_date} is not null ;;
  }

  measure: count_notes_completed {
    description: "Count of notes where is_note_completed is true"
    type: count
    filters: [is_note_completed: "Yes"]
    drill_fields: [object_details*]
  }

  measure: pct_notes_completed {
    description: "Percent of notes completed out of all notes"
    type: number
    value_format_name: percent_0
    sql: (${count_notes_completed}) / nullif(${count_notes}, 0) ;;
  }







# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------
# General Dynamic Fields
# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------


  parameter: date_grouping {
    group_label: "Parameters"
    description: "Parameter utilized to switch date granularity between month, quarter, and year."
    type: unquoted
    allowed_value: {label: "Day" value: "day"}
    allowed_value: {label: "Week" value: "week"}
    allowed_value: {label: "Month" value: "month"}
    allowed_value: {label: "Quarter" value: "quarter"}
    allowed_value: {label: "Year" value: "year"}
  }

  dimension: dynamic_note_creation_date_field{
    group_label: "Dynamic Fields"
    description: "Date field that can be set to a specified aggregate level via parameter selection."
    label_from_parameter: date_grouping
    sql:
          {% if date_grouping._parameter_value == 'day' %}
            ${note_created_date}
          {% elsif date_grouping._parameter_value == 'week' %}
            ${note_created_week}
          {% elsif date_grouping._parameter_value == 'month' %}
            ${note_created_month}
          {% elsif date_grouping._parameter_value == 'quarter' %}
            ${note_created_quarter}
          {% elsif date_grouping._parameter_value == 'year' %}
            ${note_created_year}
          {% else %}
            ${note_created_date}
          {% endif %} ;;
  }

  dimension: dynamic_note_completed_date_field{
    group_label: "Dynamic Fields"
    description: "Date field that can be set to a specified aggregate level via parameter selection."
    label_from_parameter: date_grouping
    sql:
          {% if date_grouping._parameter_value == 'day' %}
            ${note_completed_date}
          {% elsif date_grouping._parameter_value == 'week' %}
            ${note_completed_week}
          {% elsif date_grouping._parameter_value == 'month' %}
            ${note_completed_month}
          {% elsif date_grouping._parameter_value == 'quarter' %}
            ${note_completed_quarter}
          {% elsif date_grouping._parameter_value == 'year' %}
            ${note_completed_year}
          {% else %}
            ${note_completed_date}
          {% endif %} ;;
  }



# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------
# Sets
# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------

  set: object_details {
    fields: [
      note_id,
      note_vitally_link,
      note_assignee_email,
      note_category_name,
      note_subject,
      note_tags,
      note_created_date,
      note_due_date,
      note_completed_date
    ]
  }








}
