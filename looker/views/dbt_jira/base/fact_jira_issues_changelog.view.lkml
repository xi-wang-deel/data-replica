# view: fact_jira_issues_changelog {
#   sql_table_name: "DBT_JIRA"."FACT_JIRA_ISSUES_CHANGELOG"
#     ;;
#
#   dimension: field_changed_by {
#     type: string
#     sql: ${TABLE}."FIELD_CHANGED_BY" ;;
#   }
#
#   dimension: field_name {
#     type: string
#     sql: ${TABLE}."FIELD_NAME" ;;
#   }
#
#   dimension: field_option_name {
#     type: string
#     sql: ${TABLE}."FIELD_OPTION_NAME" ;;
#   }
#
#   dimension_group: field_updated {
#     type: time
#     timeframes: [
#       raw,
#       time,
#       date,
#       week,
#       month,
#       quarter,
#       year
#     ]
#     sql: CAST(${TABLE}."FIELD_UPDATED_AT" AS TIMESTAMP_NTZ) ;;
#   }
#
#   dimension: issue_id {
#     type: number
#     sql: ${TABLE}."ISSUE_ID" ;;
#   }
#
#   dimension: jira_issues_changelog_id {
#     type: string
#     primary_key: yes
#     sql: ${TABLE}."JIRA_ISSUES_CHANGELOG_ID" ;;
#   }
#
#   dimension: new_field_value {
#     type: string
#     sql: ${TABLE}."NEW_FIELD_VALUE" ;;
#   }
#
#   dimension: sprint_id {
#     type: number
#     sql: ${TABLE}."SPRINT_ID" ;;
#   }
#
#   dimension: status_update {
#     type: string
#     sql: ${TABLE}."STATUS_UPDATE" ;;
#   }
#
#   dimension: update_is_active {
#     type: yesno
#     sql: ${TABLE}."UPDATE_IS_ACTIVE" ;;
#   }
#
#   dimension: was_change_in_sprint {
#     type: yesno
#     sql: ${TABLE}."WAS_CHANGE_IN_SPRINT" ;;
#   }
#
#   measure: count {
#     type: count
#     drill_fields: [field_option_name, field_name]
#   }
# }
#
