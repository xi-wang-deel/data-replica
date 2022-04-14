view: dim_jira_boards {
  sql_table_name: "DBT_JIRA"."DIM_JIRA_BOARDS"
          ;;

    dimension: issue_id {
      type: number
      primary_key: yes
      sql: ${TABLE}."ISSUE_ID" ;;
    }

    dimension: board_id {
      type: number
      sql: ${TABLE}."BOARD_ID" ;;
    }

    dimension: boad_name {
      type: string
      sql: ${TABLE}."BOARD_NAME" ;;
    }

    dimension: boad_type {
      type: string
      sql: ${TABLE}."BOARD_TYPE" ;;
    }
  }
