 view: dim_jira_issue_labels {
   derived_table: {
     sql: select distinct
         issue_id,
         f.value::string as label_value
       from dbt_jira.fact_jira_issues, table(flatten(labels_array)) f
        ;;
   }

   measure: count {
     type: count
     drill_fields: [detail*]
    description: "Count Aggregation - Counts each row in a group"
   }

   dimension: issue_id {
     type: number
     sql: ${TABLE}."ISSUE_ID" ;;
    description: "Primary Key: JIRA identifier"
   }

   dimension: label_value {
     type: string
     sql: ${TABLE}."LABEL_VALUE" ;;
    description: "Label/Tag inserted to Issue"
   }

   set: detail {
     fields: [issue_id, label_value]
   }

   ### custom measures ###

   measure: count_distinct_labels {
     type: count_distinct
     sql: ${label_value} ;;
     description: "Distinct count of labels of the selected issue(s)"
   }
 }
