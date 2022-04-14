view: dim_jira_bugs {
    sql_table_name: "DBT_JIRA"."DIM_JIRA_PRODUCT_BUGS"
      ;;

    dimension_group: created_day{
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


    dimension: id {
      type: number
      primary_key: yes
      sql: ${TABLE}."ISSUE_ID" ;;
    }

    dimension: bug_type {
      type: string
      sql: ${TABLE}."BUG_TYPE" ;;
      description: "Indicates type of Bug Escalated"
    }

    measure: count {
      type: count
      drill_fields: [bug_detail*]
    }

  set: bug_detail {
    fields: [fact_jira_issues.jira_issue_link, created_day_date, bug_type, fact_jira_issues.status_name,fact_jira_issues.status_category, fact_jira_issues.priority, fact_jira_issues.assignee,fact_jira_issues.issue_type, fact_jira_issues.project_name, fact_jira_issues.issue_summary]
  }


  }
